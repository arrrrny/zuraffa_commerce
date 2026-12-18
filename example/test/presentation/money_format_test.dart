import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant;
import 'package:zuraffa_commerce_example/src/presentation/money_format.dart';

void main() {
  test('two-decimal currencies render their fraction', () {
    expect(
      formatMoney(const ZfaMoney(amountMinor: 12999, currencyCode: 'USD')),
      '129.99 USD',
    );
    expect(
      formatMoney(const ZfaMoney(amountMinor: 189999, currencyCode: 'TRY')),
      '1899.99 TRY',
    );
  });

  test('a zero-decimal currency renders no fraction', () {
    expect(
      formatMoney(const ZfaMoney(amountMinor: 1899, currencyCode: 'JPY')),
      '1899 JPY',
    );
  });

  test('a three-decimal currency pads to its exponent', () {
    expect(
      formatMoney(const ZfaMoney(amountMinor: 1234, currencyCode: 'KWD')),
      '1.234 KWD',
    );
  });

  test('a negative amount keeps its sign and exact fraction', () {
    expect(
      formatMoney(const ZfaMoney(amountMinor: -499, currencyCode: 'USD')),
      '-4.99 USD',
    );
  });

  test('an RTL market keeps the currency adjacent, ahead of the amount', () {
    const aed = ZfaMarketContext(
      languageTag: 'ar-AE',
      countryCode: 'AE',
      currencyCode: 'AED',
      timeZoneId: 'Asia/Dubai',
      isRtl: true,
    );
    const usd = ZfaMarketContext(
      languageTag: 'en-US',
      countryCode: 'US',
      currencyCode: 'USD',
      timeZoneId: 'America/New_York',
      isRtl: false,
    );
    const money = ZfaMoney(amountMinor: 12999, currencyCode: 'AED');

    final rtl = formatMoneyForMarket(money, aed);
    expect(rtl, 'AED 129.99');
    expect('AED'.allMatches(rtl).length, 1);

    expect(formatMoneyForMarket(money, usd), '129.99 AED');
  });
}
