import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/src/bundle/fake_graphql_transport.dart';
import 'package:zuraffa_commerce/testing.dart';

/// The Admin-preview channel query, decoded with the generated [Channel].
///
/// The vendure train this package resolves (8.0.0-dev.51) has no Admin
/// registry yet, so the Admin-preview surface is exercised at the GraphQL
/// root-field level: the fake port serves the fixture, the operation decodes
/// it through the same generated entity the registry will use.
GraphqlOperation<Map<String, Object?>, Channel> adminChannelQuery() =>
    GraphqlOperation<Map<String, Object?>, Channel>(
      document:
          'query Channels { channels { items { id code token } totalItems } }',
      operationName: 'Channels',
      decodeData: (data) {
        final channels = data['channels']! as Map<String, Object?>;
        final items = channels['items']! as List<Object?>;
        return Channel.fromWire(items.first as Map<String, Object?>);
      },
    );

/// The Admin-preview channel mutation, decoded with the generated [Channel].
GraphqlOperation<Map<String, Object?>, Channel> adminChannelMutation() =>
    GraphqlOperation<Map<String, Object?>, Channel>(
      document: r'mutation UpdateChannel($id: ID!) { updateChannel(id: $id) { id code token } }',
      operationName: 'UpdateChannel',
      kind: GraphqlOperationKind.mutation,
      decodeData: (data) =>
          Channel.fromWire(data['updateChannel']! as Map<String, Object?>),
    );

void main() {
  final context = ZfaContext.root();

  group('Shop surface', () {
    test('a query serves the zuraffa_vendure product fixture', () async {
      final port = FakeGraphQLPort();

      final products = await VendureCommerce.create(port: port).catalog
          .products();

      expect(products.errorOrNull, isNull, reason: '${products.errorOrNull}');
      expect(products.valueOrNull!.items, isNotEmpty);
      expect(port.count('products'), 1);
      expect(port.sent.single.kind, 'query');
    });

    test('a mutation serves the zuraffa_vendure order fixture', () async {
      final port = FakeGraphQLPort();

      final outcome = await VendureCommerce.create(port: port).order
          .addVariant('variant-1', 2, context: context);

      expect(outcome, isA<VendureApplied<Order>>());
      expect(port.count('addItemToOrder'), 1);
      expect(port.sent.single.kind, 'mutation');
    });
  });

  group('Admin-preview surface', () {
    test('a query serves the channel fixture', () async {
      final port = FakeGraphQLPort();

      final result = await port.execute(adminChannelQuery(), context: context);

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull!.data!.code, isNotEmpty);
      expect(port.count('channels'), 1);
      expect(port.sent.single.kind, 'query');
    });

    test('a mutation serves the channel fixture', () async {
      final port = FakeGraphQLPort();

      final result = await port.execute(
        adminChannelMutation(),
        variables: <String, Object?>{'id': 'channel-1'},
        context: context,
      );

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(port.count('updateChannel'), 1);
      expect(port.sent.single.kind, 'mutation');
    });
  });

  group('MockScenarioPolicy', () {
    Future<Result<VendurePage<Product>, AppFailure>> productsWith(
      FakeGraphQLPort port,
    ) => VendureCommerce.create(port: port).catalog.products();

    test('happyPath serves the fixture', () async {
      final port = FakeGraphQLPort(policy: MockScenarioPolicy.happyPath);

      final result = await productsWith(port);

      expect(result, isA<Ok<VendurePage<Product>, AppFailure>>());
      expect(port.count('products'), 1);
    });

    test('empty serves an empty collection', () async {
      final port = FakeGraphQLPort(policy: MockScenarioPolicy.empty);

      final result = await productsWith(port);

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull!.items, isEmpty);
      expect(port.count('products'), 1);
    });

    test('empty serves an empty list', () async {
      final port = FakeGraphQLPort(policy: MockScenarioPolicy.empty);

      final result = await VendureCommerce.create(port: port).order
          .getNextOrderStates(
            VendureCommerceIntent(
              refresh: false,
              operation: VendureCommerceOperation.nextOrderStates,
              variables: const <String, Object?>{},
            ),
            context,
          );

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull, isEmpty);
    });

    // Kills the `_seed` mutants in fake_graphql_port.dart: the seeded
    // `collections` connection ([collectionWire()]) and the seeded
    // `nextOrderStates` list (['AddingItems', 'ArrangingPayment']) must be
    // served with their real contents by the default policy, so emptying
    // either (==> []) is detected.
    test(
      'seeded collections serves the collection wire (not emptied)',
      () async {
        final port = FakeGraphQLPort(); // default serves the seeds

        final result = await port.execute(
          GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
            document:
                'query Collections { collections { items { id } totalItems } }',
            operationName: 'Collections',
            decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
          ),
          context: context,
        );

        expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
        final data = result.valueOrNull!.data!;
        final collections = data['collections']! as Map<String, Object?>;
        final items = collections['items']! as List<Object?>;
        expect(items, hasLength(1), reason: 'seeded collectionWire');
        expect(collections['totalItems'], 1);
      },
    );

    test('seeded nextOrderStates serves both states (not emptied)', () async {
      final port = FakeGraphQLPort(); // default serves the seeds

      final result = await VendureCommerce.create(port: port).order
          .getNextOrderStates(
            VendureCommerceIntent(
              refresh: false,
              operation: VendureCommerceOperation.nextOrderStates,
              variables: const <String, Object?>{},
            ),
            context,
          );

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull, ['AddingItems', 'ArrangingPayment']);
    });

    test('empty serves an absent result for a nullable read', () async {
      final port = FakeGraphQLPort(policy: MockScenarioPolicy.empty);

      final result = await VendureCommerce.create(port: port).order
          .activeOrder();

      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      expect(result.valueOrNull, isNull);
    });

    test('failure answers a typed network failure', () async {
      final port = FakeGraphQLPort(policy: MockScenarioPolicy.failure);

      final result = await productsWith(port);

      expect(result.errorOrNull, isA<NetworkFailure>());
      expect(port.count('products'), 1);
    });

    test('timeout answers a typed timeout failure', () async {
      final port = FakeGraphQLPort(policy: MockScenarioPolicy.timeout);

      final result = await productsWith(port);

      expect(result.errorOrNull, isA<TimeoutFailure>());
      expect(port.count('products'), 1);
    });

    test('cancelled answers a typed cancellation failure', () async {
      final port = FakeGraphQLPort(policy: MockScenarioPolicy.cancelled);

      final result = await productsWith(port);

      expect(result.errorOrNull, isA<CancelledFailure>());
      expect(port.count('products'), 1);
    });

    test('a subscription plays the same policy', () async {
      final port = FakeGraphQLPort(policy: MockScenarioPolicy.failure);

      final events = await port
          .subscribe(
            const GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
              document: '{ products { totalItems } }',
              operationName: 'Products',
              kind: GraphqlOperationKind.subscription,
              decodeData: BoundaryOk.new,
            ),
            context: context,
          )
          .toList();

      expect(events, hasLength(1));
      expect(
        events.single,
        isA<Err<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>>(),
      );
      expect(events.single.errorOrNull, isA<NetworkFailure>());
    });
  });

  group('vendureEndpoint swap', () {
    test('an endpoint swaps only the transport, and mock-first stays '
        'offline', () async {
      final endpoint = Uri.parse('https://shop.example/shop-api');
      final mock = ZuraffaCommerceBundle(config: ZuraffaCommerceConfig());
      final live = ZuraffaCommerceBundle(
        config: ZuraffaCommerceConfig(vendureEndpoint: endpoint),
      );

      expect(mock.config.isMockFirst, isTrue);
      expect(live.config.isMockFirst, isFalse);
      expect(mock.graphqlTransport, isA<FakeGraphqlTransport>());
      expect(live.graphqlTransport, isA<HttpGraphqlTransport>());
      expect(
        (live.graphqlTransport as HttpGraphqlTransport).endpoint,
        endpoint,
      );
      expect(
        live.modules.map((module) => module.id),
        mock.modules.map((module) => module.id),
      );

      // The mock-first side starts and runs a request with no socket at all.
      expect(await mock.start(context), isA<Ok<void, AppFailure>>());
      final graphql = mock.modules.whereType<GraphqlModule>().single;
      final result = await graphql.port.execute(
        const GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
          document: '{ products { totalItems } }',
          decodeData: BoundaryOk.new,
        ),
        context: context,
      );
      expect(
        result,
        isA<Err<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>>(),
      );
      expect(
        result.errorOrNull?.message,
        'FakeGraphqlTransport has no scripted response',
      );
      expect((mock.graphqlTransport as FakeGraphqlTransport).sends, 1);
      await mock.stop();
    });
  });
}
