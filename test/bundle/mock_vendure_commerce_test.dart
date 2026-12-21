import 'package:flutter_test/flutter_test.dart';
import 'package:vendure/testing.dart'
    show FakeGraphqlPort, InMemoryVendureServer;
import 'package:vendure/vendure.dart' as vendure;
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/src/bundle/mock_vendure_commerce.dart';
import 'package:zuraffa_core/testing.dart';

/// Erases a typed `Result` to the matrix's common shape.
Future<Result<Object?, AppFailure>> _erased<T>(
  Future<Result<T, AppFailure>> call,
) async {
  switch (await call) {
    case Ok<T, AppFailure>(:final value):
      return Ok<Object?, AppFailure>(value);
    case Err<T, AppFailure>(:final failure):
      return Err<Object?, AppFailure>(failure);
  }
}

/// Turns an order-union outcome into the matrix's common shape.
///
/// A queued mutation is the offline write-behind keeping the edit, so it
/// answers the request id as an `Ok` string.
Future<Result<Object?, AppFailure>> _outcome(
  Future<VendureOrderOutcome<Order>> call,
) async {
  switch (await call) {
    case VendureApplied<Order>(:final value):
      return Ok<Object?, AppFailure>(value);
    case VendureQueued<Order>(:final requestId):
      return Ok<Object?, AppFailure>('queued:$requestId');
    case VendureRejected<Order>(:final failure):
      return Err<Object?, AppFailure>(failure);
  }
}

/// One entry point of the Shop + Admin-preview surface.
typedef _Surface = (
  String,
  Future<Result<Object?, AppFailure>> Function(MockVendureCommerce mock),
);

void main() {
  final context = ZfaContext.root();

  // The vendure package's own typed escape hatch (NOT zuraffa_graphql's
  // same-named operation, which is why commerce.dart hides one of them).
  final adminFacets =
      vendure.GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
        document: 'query getFacets { facets { items { id } totalItems } }',
        variables: const <String, Object?>{},
        encodeVariables: (variables) => variables,
        decode: (data) => data,
        rootField: 'facets',
        operationName: 'getFacets',
      );

  final shopSurface = <_Surface>[
    ('catalog.products', (m) => _erased(m.commerce.catalog.products())),
    (
      'catalog.productById',
      (m) => _erased(m.commerce.catalog.productById('product-1')),
    ),
    (
      'catalog.productBySlug',
      (m) => _erased(m.commerce.catalog.productBySlug('trail-runner')),
    ),
    (
      'catalog.search',
      (m) => _erased(
        m.commerce.catalog.search(<String, Object?>{'term': 'trail'}),
      ),
    ),
    ('order.activeOrder', (m) => _erased(m.commerce.order.activeOrder())),
    (
      'order.addVariant',
      (m) => _outcome(
        m.commerce.order.addVariant('variant-1', 1, context: context),
      ),
    ),
    (
      'order.applyCouponCode',
      (m) => _outcome(
        m.commerce.order.applyCouponCode('SPRING-10', context: context),
      ),
    ),
    (
      'order.selectShippingMethod',
      (m) => _outcome(
        m.commerce.order.selectShippingMethod('shipping-1', context: context),
      ),
    ),
    (
      'customer.activeCustomer',
      (m) => _erased(m.commerce.customer.activeCustomer()),
    ),
    ('customer.currentUser', (m) => _erased(m.commerce.customer.currentUser())),
    (
      'customer.updateProfile',
      (m) => _erased(
        m.commerce.customer.updateProfile(<String, Object?>{
          'firstName': 'Ada',
        }),
      ),
    ),
    (
      'auth.loginNative',
      (m) => _erased(
        m.commerce.auth.loginNative('ada@example.com', 'secret', context),
      ),
    ),
    (
      'auth.register',
      (m) => _erased(m.commerce.auth.register('ada@example.com', context)),
    ),
    (
      'auth.logoutAndClear',
      (m) => _erased(m.commerce.auth.logoutAndClear(context)),
    ),
    // Admin-preview: the Sys API read and the custom escape hatch.
    ('system.activeChannel', (m) => _erased(m.commerce.system.activeChannel())),
    (
      'admin.customQuery',
      (m) => _erased(
        m.commerce.custom.query<Map<String, Object?>, Map<String, Object?>>(
          adminFacets,
          context,
        ),
      ),
    ),
  ];

  group('happyPath', () {
    for (final (name, call) in shopSurface) {
      test('$name succeeds', () async {
        final result = await call(MockVendureCommerce());
        expect(result, isA<Ok<Object?, AppFailure>>(), reason: '$result');
      });
    }

    test('reads the seeded shop and records every call', () async {
      final mock = MockVendureCommerce();

      expect(
        (await mock.commerce.catalog.products()).valueOrNull?.items,
        isNotEmpty,
      );
      expect(
        (await mock.commerce.order.activeOrder()).valueOrNull?.id,
        'order-0',
      );
      expect(
        (await mock.commerce.customer.activeCustomer()).valueOrNull,
        isNotNull,
      );
      expect(
        (await mock.commerce.customer.currentUser()).valueOrNull,
        isNotNull,
      );
      final channel =
          (await mock.commerce.system.activeChannel()).valueOrNull;
      expect(channel?.code, 'default');
      // The wire identity, not only the code: the id and token are what a
      // caller forwards on every later request, so a mutated literal there
      // would silently mis-route the whole session.
      expect(channel?.id, 'channel-1');
      expect(channel?.token, 'channel-token');
      final applied = await mock.commerce.order.addVariant(
        'variant-1',
        1,
        context: context,
      );
      expect(applied, isA<VendureApplied<Order>>());
      expect((applied as VendureApplied<Order>).value.id, 'order-1');
      final facets = await mock.commerce.custom
          .query<Map<String, Object?>, Map<String, Object?>>(
            adminFacets,
            context,
          );
      expect(facets.valueOrNull, <String, Object?>{
        'items': <Object?>[],
        'totalItems': 0,
      });
      expect(mock.calls.map((call) => call.rootField), contains('products'));
    });
  });

  group('empty', () {
    test('answers empty connections and absent singles', () async {
      final mock = MockVendureCommerce(policy: MockScenarioPolicy.empty);

      final products = await mock.commerce.catalog.products();
      expect(products.valueOrNull?.items, isEmpty);
      final search = await mock.commerce.catalog.search(<String, Object?>{
        'term': 'trail',
      });
      expect(search.valueOrNull?.items, isEmpty);
      expect((await mock.commerce.order.activeOrder()).valueOrNull, isNull);
      expect(
        (await mock.commerce.customer.activeCustomer()).valueOrNull,
        isNull,
      );
      expect((await mock.commerce.customer.currentUser()).valueOrNull, isNull);
      expect(
        (await mock.commerce.catalog.productById('product-1')).errorOrNull,
        isNotNull,
      );
      expect(
        (await mock.commerce.system.activeChannel()).errorOrNull,
        isNotNull,
      );
    });

    test('use re-seeds: happy restores the catalog', () async {
      final mock = MockVendureCommerce(policy: MockScenarioPolicy.empty);
      expect(
        (await mock.commerce.catalog.products()).valueOrNull?.items,
        isEmpty,
      );

      mock.use(MockScenarioPolicy.happyPath);

      expect(mock.policy, MockScenarioPolicy.happyPath);
      expect(
        (await mock.commerce.catalog.products()).valueOrNull?.items,
        isNotEmpty,
      );
    });
  });

  /// A broken-transport answer is typed: an `Err` carrying the mock code, or
  /// one of the two designed `Ok` shapes - absent data for a nullable read, or
  /// the request id of a cart edit the offline write-behind queued.
  void expectTyped(
    Result<Object?, AppFailure> result,
    String code, {
    required String name,
  }) {
    final failure = result.errorOrNull;
    if (failure != null) {
      expect(failure.code, code, reason: name);
      return;
    }
    final value = result.valueOrNull;
    expect(
      value == null || (value is String && value.startsWith('queued:')),
      isTrue,
      reason: '$name answered $value',
    );
  }

  for (final (policy, code) in <(MockScenarioPolicy, String)>[
    (MockScenarioPolicy.failure, 'vendure.mock_failure'),
    (MockScenarioPolicy.timeout, 'vendure.mock_timeout'),
    (MockScenarioPolicy.cancelled, 'vendure.mock_cancelled'),
  ]) {
    group(policy.name, () {
      for (final (name, call) in shopSurface) {
        test('$name answers a typed failure', () async {
          final result = await call(MockVendureCommerce(policy: policy));

          expectTyped(result, code, name: name);
        });
      }
    });
  }

  test('fromConfig is the mock-first swap: null once an endpoint is set', () {
    expect(MockVendureCommerce.fromConfig(ZuraffaCommerceConfig()), isNotNull);
    expect(
      MockVendureCommerce.fromConfig(
        ZuraffaCommerceConfig(
          vendureEndpoint: Uri.parse('https://shop.example/shop-api'),
        ),
      ),
      isNull,
    );
  });

  test('the port and the shop are the vendure testing harness', () {
    final mock = MockVendureCommerce();

    expect(mock.port, isA<FakeGraphqlPort>());
    expect(mock.server, isA<InMemoryVendureServer>());
  });
}
