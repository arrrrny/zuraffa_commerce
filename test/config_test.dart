import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config.dart';

void main() {
  test('the default config is mock-first: USD market, null endpoint', () {
    final config = ZuraffaCommerceConfig();

    expect(config.initialMarket.currencyCode, 'USD');
    expect(config.initialMarket.countryCode, 'US');
    expect(config.vendureEndpoint, isNull);
  });
}
