import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config_x.dart';

void main() {
  test('the default config is mock-first: USD market, null endpoint', () {
    final config = ZuraffaCommerceConfig();

    expect(config.initialMarket.currencyCode, 'USD');
    expect(config.initialMarket.countryCode, 'US');
    expect(config.vendureEndpoint, isNull);
  });

  test('isMockFirst is true exactly when the endpoint is null', () {
    expect(ZuraffaCommerceConfig().isMockFirst, isTrue);
    expect(
      ZuraffaCommerceConfig(
        vendureEndpoint: Uri.parse('https://shop.example/shop-api'),
      ).isMockFirst,
      isFalse,
    );
  });

  test('validate accepts absolute http(s) endpoints and rejects others', () {
    expect(ZuraffaCommerceConfig().validate(), isA<Ok<void, AppFailure>>());
    expect(
      ZuraffaCommerceConfig(
        vendureEndpoint: Uri.parse('https://shop.example/shop-api'),
      ).validate(),
      isA<Ok<void, AppFailure>>(),
    );
    expect(
      ZuraffaCommerceConfig(vendureEndpoint: Uri.parse('shop-api')).validate(),
      isA<Err<void, AppFailure>>(),
      reason: 'relative URI',
    );
    expect(
      ZuraffaCommerceConfig(
        vendureEndpoint: Uri.parse('ftp://shop.example'),
      ).validate(),
      isA<Err<void, AppFailure>>(),
      reason: 'non-http scheme',
    );
  });

  test('an explicit market is preserved exactly', () {
    const market = ZfaMarketContext(
      languageTag: 'tr-TR',
      countryCode: 'TR',
      currencyCode: 'TRY',
      timeZoneId: 'Europe/Istanbul',
      isRtl: false,
    );

    expect(ZuraffaCommerceConfig(initialMarket: market).initialMarket, market);
  });

  test('a live endpoint is kept and marks the config live', () {
    final endpoint = Uri.parse('https://shop.example/shop-api');
    final config = ZuraffaCommerceConfig(vendureEndpoint: endpoint);

    expect(config.vendureEndpoint, endpoint);
    expect(config.isMockFirst, isFalse);
  });

  test('the config survives a wire round trip unchanged', () {
    final config = ZuraffaCommerceConfig(
      initialMarket: const ZfaMarketContext(
        languageTag: 'ar-AE',
        countryCode: 'AE',
        currencyCode: 'AED',
        timeZoneId: 'Asia/Dubai',
        isRtl: true,
      ),
      vendureEndpoint: Uri.parse('https://shop.example/shop-api'),
    );

    final decoded = ZuraffaCommerceConfig.fromWire(config.toWire());

    expect(decoded.valueOrNull, config);
  });
}
