import 'package:vendure/testing.dart' as vendure_testing;
import 'package:vendure/vendure.dart' hide GraphqlOperation;
import 'package:zuraffa_core/testing.dart'
    show MockScenarioPolicy, ZfaVirtualClock;
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

/// A mock-first [GraphqlPort] for the Shop + Admin-preview commerce surface.
///
/// Every answer comes from deterministic `zuraffa_vendure` fixtures served by
/// an [InMemoryVendureServer] - no socket is ever opened - and [policy] plays
/// one [MockScenarioPolicy] state on every call:
///
/// * [MockScenarioPolicy.happyPath] serves the seeded fixture;
/// * [MockScenarioPolicy.empty] serves an empty collection
///   (`items: []`), an empty list, or a `null` absent result;
/// * [MockScenarioPolicy.failure], [MockScenarioPolicy.timeout] and
///   [MockScenarioPolicy.cancelled] answer the matching typed [AppFailure].
///
/// The Admin-preview surface is served as plain root fields (`channels`,
/// `updateChannel`): the vendure train this package resolves predates the
/// Admin registry, so an admin operation is a [GraphqlOperation] decoded with
/// the generated admin entity.
final class FakeGraphQLPort implements GraphqlPort {
  /// Creates a port playing [policy], with fixtures already seeded.
  FakeGraphQLPort({this.policy = MockScenarioPolicy.happyPath, ZfaClock? clock})
    : clock = clock ?? ZfaVirtualClock(0) {
    server = vendure_testing.InMemoryVendureServer();
    _seed(server);
    _inner = vendure_testing.FakeGraphqlPort(
      handler: server.handle,
      clock: this.clock,
    );
  }

  /// The scenario this port plays on every call.
  final MockScenarioPolicy policy;

  /// The deterministic clock the harness reads.
  final ZfaClock clock;

  /// The in-memory Vendure the fixtures are seeded into.
  late final vendure_testing.InMemoryVendureServer server;

  late final vendure_testing.FakeGraphqlPort _inner;

  /// Every call the port received, in order.
  List<vendure_testing.FakeGraphqlCall> get sent => _inner.sent;

  /// How many calls named [operation] (by root field) were sent.
  int count(String operation) => _inner.count(operation);

  @override
  Future<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  execute<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) {
    _play(vendure_testing.rootFieldOf(operation.document) ?? '');
    return _inner.execute(operation, variables: variables, context: context);
  }

  @override
  Stream<Result<GraphqlResponseEnvelope<TData>, AppFailure>>
  subscribe<TVariables, TData>(
    GraphqlOperation<TVariables, TData> operation, {
    TVariables? variables,
    required ZfaContext context,
  }) {
    _play(vendure_testing.rootFieldOf(operation.document) ?? '');
    return _inner.subscribe(operation, variables: variables, context: context);
  }

  /// The one policy switch shared by [execute] and [subscribe], so the two
  /// entry points cannot drift.
  void _play(String rootField) {
    switch (policy) {
      case MockScenarioPolicy.happyPath:
        return;
      case MockScenarioPolicy.empty:
        _inner.enqueue(rootField, <String, Object?>{
          rootField: _emptyValue(rootField),
        });
      case MockScenarioPolicy.failure:
        _inner.enqueueFailure(
          rootField,
          AppFailure.network(
            message: 'mock network failure',
            code: 'mock.failure',
          ),
        );
      case MockScenarioPolicy.timeout:
        _inner.enqueueFailure(
          rootField,
          AppFailure.timeout(message: 'mock request timed out'),
        );
      case MockScenarioPolicy.cancelled:
        _inner.enqueueFailure(
          rootField,
          AppFailure.cancelled(message: 'mock request cancelled'),
        );
    }
  }

  /// The empty form of the seeded answer for [rootField]: an empty connection,
  /// an empty list, or an absent (`null`) result.
  Object? _emptyValue(String rootField) {
    final seeded = server.get(rootField);
    if (seeded is Map<String, Object?> && seeded.containsKey('items')) {
      return <String, Object?>{'items': <Object?>[], 'totalItems': 0};
    }
    if (seeded is List<Object?>) return <Object?>[];
    return null;
  }

  static void _seed(vendure_testing.InMemoryVendureServer server) {
    server
      ..set(
        'products',
        vendure_testing.VendureFixtures.connection(<Map<String, Object?>>[
          vendure_testing.VendureFixtures.productWire(),
        ]),
      )
      ..set('product', vendure_testing.VendureFixtures.productWire())
      ..set(
        'collections',
        vendure_testing.VendureFixtures.connection(<Map<String, Object?>>[
          vendure_testing.VendureFixtures.collectionWire(),
        ]),
      )
      ..set('activeOrder', vendure_testing.VendureFixtures.orderWire())
      ..set('activeCustomer', vendure_testing.VendureFixtures.customerWire())
      ..set('nextOrderStates', <String>['AddingItems', 'ArrangingPayment'])
      ..set(
        'addItemToOrder',
        vendure_testing.VendureFixtures.orderWire(seed: 1),
      )
      ..set('channels', _channelList())
      ..set('updateChannel', _channelWire());
  }

  static Map<String, Object?> _channelWire({int seed = 0}) =>
      ChannelMockData.single(seed: seed).toWire();

  static Map<String, Object?> _channelList() => <String, Object?>{
    'items': <Object?>[_channelWire()],
    'totalItems': 1,
  };
}
