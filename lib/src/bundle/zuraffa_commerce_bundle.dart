import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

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
  }) {
    final transport = graphqlTransport ?? _defaultTransport(config);
    return ZuraffaCommerceBundle._(
      config: config,
      graphqlTransport: transport,
      children:
          children ??
          <ZfaModule>[
            GraphqlModule(
              transport: transport,
              interceptors: config.isMockFirst
                  ? const <ZfaMiddleware<GraphqlRequest, GraphqlWireResponse>>[]
                  : <ZfaMiddleware<GraphqlRequest, GraphqlWireResponse>>[
                      // Outermost: an in-flight duplicate is collapsed before
                      // it consumes breaker or bulkhead capacity. Only
                      // idempotent requests share a key - coalescing two
                      // identical mutations would drop one side effect.
                      DedupeMiddleware<GraphqlRequest, GraphqlWireResponse>(
                        digest: (request) => request.idempotent
                            ? '${request.document}@${request.operationName}'
                                  '@${request.variables}'
                            : 'non-idempotent-${identityHashCode(request)}',
                      ),
                      CircuitBreakerMiddleware<
                        GraphqlRequest,
                        GraphqlWireResponse
                      >(
                        clock: clock ?? const ZfaSystemClock(),
                        channel: 'zuraffa_commerce.graphql',
                      ),
                      BulkheadMiddleware<GraphqlRequest, GraphqlWireResponse>(
                        channel: 'zuraffa_commerce.graphql',
                      ),
                      RetryMiddleware<GraphqlRequest, GraphqlWireResponse>(
                        clock: clock ?? const ZfaSystemClock(),
                      ),
                    ],
            ),
          ],
    );
  }

  ZuraffaCommerceBundle._({
    required this.config,
    required GraphqlTransport graphqlTransport,
    required List<ZfaModule> children,
  }) : _graphqlTransport = graphqlTransport,
       _children = List<ZfaModule>.unmodifiable(children);

  /// The configuration this bundle was built from.
  final ZuraffaCommerceConfig config;

  final GraphqlTransport _graphqlTransport;
  final List<ZfaModule> _children;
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
  Set<String> get dependsOn => <String>{
    // Only EXTERNAL ids: the children are composed inside this bundle, so the
    // bootstrap must not look for them as separately registered modules.
    for (final child in _children) ...child.dependsOn,
  };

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
  }
}
