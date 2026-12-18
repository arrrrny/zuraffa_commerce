import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/market/market_table.dart';

void main() {
  test('every demo market resolves to itself', () {
    for (final entry in MarketTable.demo.entries) {
      expect(MarketTable.resolve(entry.key), entry.value, reason: entry.key);
    }
  });

  test('an unsupported country answers the documented fallback', () {
    expect(MarketTable.resolve('XX'), MarketTable.fallback);
  });

  test('among the demo markets only AE and IL are RTL', () {
    expect(
      MarketTable.demo.keys.where(MarketTable.isRtl).toSet(),
      <String>{'AE', 'IL'},
    );
  });
}
