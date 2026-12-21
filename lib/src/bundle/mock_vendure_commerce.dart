import 'package:vendure/testing.dart';
import 'package:vendure/vendure.dart';
import 'package:zuraffa_core/runtime.dart';
import 'package:zuraffa_core/testing.dart';

import 'zuraffa_commerce_config/zuraffa_commerce_config.dart';
import 'zuraffa_commerce_config/zuraffa_commerce_config_x.dart';

/// A mock-first Vendure commerce surface driven by a [MockScenarioPolicy].
///
/// The port is the vendure package's [FakeGraphqlPort] in front of an
/// [InMemoryVendureServer]: the whole Shop surface (catalog, cart/order,
/// customer, auth) plus the Admin-preview reads (`activeChannel`, `me`, a
/// custom admin query) answer from one seeded shop, and each of the five
/// [MockScenarioPolicy] states answers its own shape:
///
/// * [MockScenarioPolicy.happyPath] - the seeded catalog, order, customer and
///   channel, and every cart mutation applied to a seeded order.
/// * [MockScenarioPolicy.empty] - empty connections and absent single
///   results (`activeOrder`, `activeCustomer`, `me`, `activeChannel`).
/// * [MockScenarioPolicy.failure], [MockScenarioPolicy.timeout],
///   [MockScenarioPolicy.cancelled] - a typed [AppFailure] from the port,
///   never a throw.
///
/// `ZuraffaCommerceConfig(vendureEndpoint: uri)` selects the live transport
/// instead: [fromConfig] answers `null` once an endpoint is configured.
final class MockVendureCommerce {
  /// Creates the mock shop in [policy].
  MockVendureCommerce({
    MockScenarioPolicy policy = MockScenarioPolicy.happyPath,
    ZfaVirtualClock? clock,
  }) : _client = FakeVendureClient(clock: clock) {
    use(policy);
  }

  final FakeVendureClient _client;
  MockScenarioPolicy _policy = MockScenarioPolicy.happyPath;

  /// The wired commerce client: auth, catalog, order, customer, system and
  /// custom operations over the fake port.
  VendureCommerce get commerce => _client.commerce;

  /// The scriptable GraphQL port in front of the in-memory shop.
  FakeGraphqlPort get port => _client.port;

  /// The in-memory shop answering the port.
  InMemoryVendureServer get server => _client.server;

  /// The policy in force.
  MockScenarioPolicy get policy => _policy;

  /// Every call the port received, in order.
  List<FakeGraphqlCall> get calls =>
      List<FakeGraphqlCall>.unmodifiable(port.sent);

  /// The mock for [config], or `null` when it names a live endpoint.
  ///
  /// This is the one-line swap the bundle honors: mock-first by default,
  /// the real HTTP transport as soon as `vendureEndpoint` is set.
  static MockVendureCommerce? fromConfig(ZuraffaCommerceConfig config) =>
      config.isMockFirst ? MockVendureCommerce() : null;

  /// Applies [policy]: re-seeds the shop, then sets the typed failure, if any.
  void use(MockScenarioPolicy policy) {
    _policy = policy;
    _seed(empty: policy == MockScenarioPolicy.empty);
    port.offlineError = switch (policy) {
      MockScenarioPolicy.happyPath || MockScenarioPolicy.empty => null,
      MockScenarioPolicy.failure => AppFailure.network(
        message: 'mock network failure',
        code: 'vendure.mock_failure',
      ),
      MockScenarioPolicy.timeout => AppFailure.timeout(
        message: 'mock timeout',
        code: 'vendure.mock_timeout',
      ),
      MockScenarioPolicy.cancelled => AppFailure.cancelled(
        message: 'mock cancelled',
        code: 'vendure.mock_cancelled',
      ),
    };
  }

  void _seed({required bool empty}) {
    final server = this.server..clear();
    final product = VendureFixtures.productWire();
    final order = VendureFixtures.orderWire();
    server
      ..set(
        'products',
        empty
            ? VendureFixtures.connection(const <Map<String, Object?>>[])
            : VendureFixtures.connection(<Map<String, Object?>>[product]),
      )
      ..set('product', empty ? null : product)
      ..set(
        'search',
        // The SDK's SearchResponse needs its own item shape; the empty,
        // well-formed connection still exercises the whole decode path.
        <String, Object?>{
          'items': <Object?>[],
          'totalItems': 0,
          'collections': <Object?>[],
          'facetValues': <Object?>[],
        },
      )
      ..set('activeOrder', empty ? null : order)
      ..set('activeCustomer', empty ? null : VendureFixtures.customerWire())
      ..set('me', empty ? null : VendureFixtures.currentUser())
      ..set(
        'activeChannel',
        empty
            ? null
            : <String, Object?>{
                'id': 'channel-1',
                'token': 'channel-token',
                'code': 'default',
                'createdAt': '2026-01-01T00:00:00.000Z',
                'updatedAt': '2026-01-01T00:00:00.000Z',
                'defaultCurrencyCode': 'USD',
                'defaultLanguageCode': 'en',
                'pricesIncludeTax': false,
                'availableCurrencyCodes': <Object?>['USD'],
              },
      )
      // Shop cart/order mutations answer the applied order.
      ..set('addItemToOrder', VendureFixtures.orderWire(seed: 1))
      ..set('applyCouponCode', VendureFixtures.orderWire(seed: 2))
      ..set('adjustOrderLine', VendureFixtures.orderWire(seed: 3))
      ..set('removeOrderLine', VendureFixtures.orderWire(seed: 4))
      ..set('setOrderShippingMethod', VendureFixtures.orderWire(seed: 5))
      // Auth and customer mutations.
      ..set('login', VendureFixtures.currentUser())
      ..set('logout', <String, Object?>{'success': true})
      ..set('registerCustomerAccount', <String, Object?>{'success': true})
      ..set('updateCustomer', VendureFixtures.customerWire(seed: 2))
      // Admin-preview: the custom escape hatch answers this root field.
      ..set('facets', <String, Object?>{'items': <Object?>[], 'totalItems': 0});
  }
}
