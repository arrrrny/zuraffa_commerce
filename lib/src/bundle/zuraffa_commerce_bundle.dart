import 'dart:io';

import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

import '../../plugins.dart';
import 'dedupe_key.dart';
import 'fake_graphql_transport.dart';
import 'zuraffa_commerce_config/zuraffa_commerce_config.dart';
import 'zuraffa_commerce_config/zuraffa_commerce_config_x.dart';

/// The one-call commerce module: registers the whole stack as a [ZfaModule].
///
/// Mock-first by default: with no `vendureEndpoint` the GraphQL module runs on
/// an offline [FakeGraphqlTransport]. Setting the endpoint swaps ONLY that
/// transport for an [HttpGraphqlTransport] - every other registration stays
/// identical (US2.3).
///
/// The ten platform/storage/ops packages are composed as child modules with
/// mock-first defaults, and each one is injectable so a device swaps a port
/// without touching this API: [AuthModule], [SessionModule],
/// [PurchaseModule], [SubscriptionsModule], [StorageModule],
/// [PermissionsModule], [NotificationsModule], [MessagingModule],
/// [FilePickerModule], and the MinIO-backed [ObjectStoragePort] seam
/// (`zuraffa_minio` supplies the client, `zuraffa_storage` the port).
///
/// Passing [children] replaces that whole default composition: the
/// per-module injections and [graphqlTransport] shape only the default set,
/// and nothing from it is constructed when an explicit child list is given.
///
/// In live mode the GraphQL child runs behind the layers `zuraffa_core`
/// exposes over a wire pipeline: in-flight dedupe (idempotent requests only),
/// circuit breaker, bulkhead and retry. FR-013 also names a store cache, a
/// failure classifier and a flight recorder: the store cache is a
/// `ZfaStore`-intent layer that decodes a typed intent and cannot wrap a
/// GraphQL wire request, and the classifier/recorder are `zuraffa` runtime
/// providers - `zuraffa` is not a direct dependency here
/// (`docs/fleet-misfires.md` M8), so an app supplies them through its own
/// bootstrap.
final class ZuraffaCommerceBundle extends ZfaModule {
  factory ZuraffaCommerceBundle({
    required ZuraffaCommerceConfig config,
    GraphqlTransport? graphqlTransport,
    List<ZfaModule>? children,
    ZfaClock? clock,
    AuthModule? auth,
    SessionModule? session,
    PurchaseModule? purchase,
    SubscriptionsModule? subscriptions,
    StorageModule? storage,
    PermissionsModule? permissions,
    NotificationsModule? notifications,
    MessagingModule? messaging,
    FilePickerModule? filePicker,
    Directory? sessionStoreDir,
    SecureStoragePort? sessionSecrets,
    ObjectStoragePort? objectStorage,
  }) {
    final transport = graphqlTransport ?? _defaultTransport(config);
    Directory? ownedSessionStoreDir;
    final List<ZfaModule> resolvedChildren;
    if (children != null) {
      // An explicit child list replaces the whole default composition: the
      // per-module injections above only shape that default set, and nothing
      // here is constructed (or created on disk) just to be discarded.
      resolvedChildren = children;
    } else {
      // Non-idempotent requests get a unique dedupe key, so dedupe can never
      // collapse two intentional mutations into one.
      var uniqueKey = 0;
      // Dependency order: a module starts before every module that names it in
      // its `dependsOn` (session -> auth, subscriptions -> purchase,
      // permissions -> notifications).
      final capabilityModules = <ZfaModule>[
        session ??
            SessionModule(
              storeDir:
                  sessionStoreDir ??
                  (ownedSessionStoreDir = _createSessionStoreDir()),
              secrets: sessionSecrets ?? InMemorySecureStorage(),
            ),
        subscriptions ?? SubscriptionsModule(),
        purchase ?? PurchaseModule(),
        auth ?? AuthModule(),
        permissions ?? PermissionsModule(),
        notifications ?? NotificationsModule(),
        storage ?? StorageModule(objectStorage: objectStorage),
        messaging ?? MessagingModule(),
        filePicker ?? FilePickerModule(),
      ];
      resolvedChildren = <ZfaModule>[
        ...capabilityModules,
        GraphqlModule(
          transport: transport,
          interceptors: config.isMockFirst
              ? const <ZfaMiddleware<GraphqlRequest, GraphqlWireResponse>>[]
              : <ZfaMiddleware<GraphqlRequest, GraphqlWireResponse>>[
                  CircuitBreakerMiddleware<GraphqlRequest, GraphqlWireResponse>(
                    clock: clock ?? const ZfaSystemClock(),
                    channel: 'zuraffa_commerce.graphql',
                  ),
                  BulkheadMiddleware<GraphqlRequest, GraphqlWireResponse>(
                    channel: 'zuraffa_commerce.graphql',
                  ),
                  DedupeMiddleware<GraphqlRequest, GraphqlWireResponse>(
                    digest: (request) =>
                        commerceDedupeKey(request, () => uniqueKey++),
                  ),
                  RetryMiddleware<GraphqlRequest, GraphqlWireResponse>(
                    clock: clock ?? const ZfaSystemClock(),
                  ),
                ],
        ),
      ];
    }
    return ZuraffaCommerceBundle._(
      config: config,
      graphqlTransport: transport,
      children: resolvedChildren,
      ownedSessionStoreDir: ownedSessionStoreDir,
    );
  }

  /// The mock-first session store root: a fresh temp directory, so a demo run
  /// never writes into the caller's working tree and two stores never share
  /// one plaintext session root.
  ///
  /// [Directory.createTemp] creates it owner-only (0700) on POSIX hosts. It is
  /// created only when the default [SessionModule] actually needs it (never
  /// for [children], an injected [SessionModule] or [sessionStoreDir]) and is
  /// deleted on [stop], so session records do not outlive the bundle. Pass
  /// [sessionStoreDir] to keep sessions across restarts.
  static Directory _createSessionStoreDir() =>
      Directory.systemTemp.createTempSync('zuraffa_commerce_sessions_');

  ZuraffaCommerceBundle._({
    required this.config,
    required this._graphqlTransport,
    required List<ZfaModule> children,
    this._ownedSessionStoreDir,
  }) : _children = List<ZfaModule>.unmodifiable(children);

  /// The configuration this bundle was built from.
  final ZuraffaCommerceConfig config;

  final GraphqlTransport _graphqlTransport;
  final List<ZfaModule> _children;

  /// The session root this bundle created for its default [SessionModule], or
  /// null when the caller supplied the module or the directory.
  ///
  /// Deleted on [stop]; a caller-supplied [sessionStoreDir] is never touched.
  Directory? _ownedSessionStoreDir;

  bool _stopped = false;

  static GraphqlTransport _defaultTransport(ZuraffaCommerceConfig config) =>
      config.isMockFirst
      ? FakeGraphqlTransport()
      : HttpGraphqlTransport(endpoint: config.vendureEndpoint!);

  /// The transport the GraphQL child runs on (visible for testing).
  GraphqlTransport get graphqlTransport => _graphqlTransport;

  /// The child modules, in start order (visible for testing).
  List<ZfaModule> get modules => _children;

  @override
  String get id => 'zuraffa_commerce';

  @override
  Set<String> get dependsOn {
    // Only EXTERNAL ids: the children are composed inside this bundle, so the
    // bootstrap must not look for them as separately registered modules. A
    // child's dependency on a sibling is an internal ordering edge.
    final childIds = <String>{for (final child in _children) child.id};
    return <String>{for (final child in _children) ...child.dependsOn}
      ..removeAll(childIds);
  }

  @override
  void registerDescriptors(ZfaTypeRegistry registry) {
    for (final child in _children) {
      child.registerDescriptors(registry);
    }
  }

  @override
  void configure(ZfaBootstrapBuilder builder) {
    for (final child in _children) {
      child.configure(builder);
    }
  }

  @override
  Future<Result<void, AppFailure>> start(ZfaContext context) async {
    final validation = config.validate();
    if (validation case Err<void, AppFailure>(:final failure)) {
      return Err<void, AppFailure>(failure);
    }
    for (final child in _children) {
      final result = await child.start(context);
      if (result case Err<void, AppFailure>(:final failure)) {
        return Err<void, AppFailure>(failure);
      }
    }
    return const Ok<void, AppFailure>(null);
  }

  @override
  Future<void> stop() async {
    if (_stopped) return;
    for (final child in _children.reversed) {
      try {
        await child.stop();
      } on Object {
        // Teardown has no caller to report to, and one bad child must not
        // strand the rest (the ZfaModule stop contract is idempotent,
        // never-throwing).
      }
    }
    _stopped = true;
    final ownedSessionStoreDir = _ownedSessionStoreDir;
    _ownedSessionStoreDir = null;
    if (ownedSessionStoreDir != null) {
      try {
        if (ownedSessionStoreDir.existsSync()) {
          await ownedSessionStoreDir.delete(recursive: true);
        }
      } on Object {
        // Same teardown contract: a retained temp dir must not make stop throw.
      }
    }
  }
}
