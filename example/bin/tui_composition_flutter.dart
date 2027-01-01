import 'package:zuraffa_commerce/commerce.dart' hide Order;
import 'package:zuraffa_commerce_example/src/application/console/console_commands.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

/// A minimal navigation port for the seam install (the TUI composition has no
/// router; the seam reads the live port for `navigate`).
final class _FakeNavigation implements ZfaNavigationPort {
  ZfaRouteState _state = const ZfaRouteState(
    location: '/commerce_tui',
    path: '/commerce_tui',
    matchedLocation: '/commerce_tui',
  );

  @override
  ZfaRouteState get currentState => _state;

  @override
  Stream<ZfaRouteState> get stateStream => const Stream<ZfaRouteState>.empty();

  @override
  List<ZfaRouteState> get windowStates => <ZfaRouteState>[_state];

  @override
  Future<Result<void, AppFailure>> goNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) {
    _state = ZfaRouteState(
      location: '/$name',
      path: name,
      matchedLocation: name,
      pathParameters: pathParameters,
      queryParameters: queryParameters,
    );
    return Future<Result<void, AppFailure>>.value(
      const Result<void, AppFailure>.ok(null),
    );
  }

  @override
  Future<Result<void, AppFailure>> goNamedScoped(
    String name, {
    String windowId = 'main',
    String? tabId,
    String? profileId,
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => goNamed(
    name,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
    context: context,
  );

  @override
  Future<Result<void, AppFailure>> pushNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => goNamed(
    name,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
    context: context,
  );

  @override
  Future<Result<void, AppFailure>> replaceNamed(
    String name, {
    Map<String, String> pathParameters = const <String, String>{},
    Map<String, String> queryParameters = const <String, String>{},
    required ZfaContext context,
  }) => goNamed(
    name,
    pathParameters: pathParameters,
    queryParameters: queryParameters,
    context: context,
  );

  @override
  Future<Result<void, AppFailure>> openDeepLink(
    Uri uri, {
    required ZfaContext context,
  }) => goNamed(uri.path, context: context);

  @override
  Future<Result<void, AppFailure>> pop(ZfaContext context) =>
      Future<Result<void, AppFailure>>.value(
        const Result<void, AppFailure>.ok(null),
      );

  @override
  Future<void> dispose() async {}
}

/// The live CLI session over the example's real composition.
///
/// Binds to the exact same `ZuraffaCommerceBundle` / `ZuraffaBootstrap`
/// composition root the UI boots (in-memory persistence), reads orders from
/// the shared container store, and reports journal/outbox depths from the
/// bootstrap's live `ZfaWalJournal` / `ZfaOutboxStorage` — not a demo
/// stand-in. The generated X-Ray seam is installed over the same container so
/// the `ext.zuraffa.*` surface backs the session.
final class TuiSession {
  TuiSession({
    required this.commands,
    required this.bootstrap,
    required this.orders,
  });

  final ConsoleCommands commands;
  final ZuraffaBootstrap bootstrap;
  final InMemoryZfaStore<Order> orders;

  Future<void> dispose() async {
    zfaXrayUninstall();
    await bootstrap.dispose();
  }
}

/// Boots the shared commerce composition, wires the console over it, and
/// installs the generated X-Ray seam over the composition container.
Future<TuiSession> composeTui() async {
  final booted = await ZuraffaBootstrap.run(
    descriptors: const <ZorphyEntityDescriptor>[Order.descriptor],
    modules: <ZfaModule>[
      ZuraffaCommerceBundle(config: ZuraffaCommerceConfig()),
    ],
    persistence: const ZfaPersistenceDescriptor.inMemory(),
  );
  final bootstrap = booted.valueOrNull;
  if (bootstrap == null) {
    throw StateError(
      'commerce composition failed to boot: ${booted.errorOrNull}',
    );
  }
  final orders = InMemoryZfaStore<Order>(
    store: bootstrap.container.requireStore(),
    descriptor: Order.descriptor,
  );
  bootstrap.container.registerStoreAdapter(orders);
  zfaXrayInstall(container: bootstrap.container, navigation: _FakeNavigation());
  final flags = <String, bool>{};
  final commands = ConsoleCommands(
    orders: orders,
    flagEnabled: (flag) => flags[flag] ?? false,
    setFlag: (flag, enabled) async {
      flags[flag] = enabled;
      return Ok(enabled);
    },
    queueDepths: () async => (
      wal: (await bootstrap.walJournal.readUncommitted()).length,
      outbox: (await bootstrap.outboxStorage.readPending()).length,
    ),
  );
  return TuiSession(commands: commands, bootstrap: bootstrap, orders: orders);
}
