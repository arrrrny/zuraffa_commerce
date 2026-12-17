import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';

void main() {
  test('the seed covers two sellers and six currencies', () {
    final products = FakeCatalog.products();
    final variants = FakeCatalog.variants();

    expect(
      products.map((p) => p.sellerId).toSet(),
      FakeCatalog.sellerIds.toSet(),
    );
    expect(
      variants.map((v) => v.price.currencyCode).toSet(),
      FakeCatalog.priceMinorByCurrency.keys.toSet(),
    );
    expect(FakeCatalog.priceMinorByCurrency, hasLength(6));
  });

  test('the seed is deterministic', () {
    expect(FakeCatalog.products(), FakeCatalog.products());
    expect(FakeCatalog.variants(), FakeCatalog.variants());
  });

  test('prices are minor-unit integers with the currency they belong to', () {
    for (final variant in FakeCatalog.variants()) {
      expect(
        variant.price.amountMinor,
        FakeCatalog.priceMinorByCurrency[variant.price.currencyCode],
      );
    }
  });

  test('the AED market is RTL and the others are not', () {
    final contexts = FakeCatalog.marketContexts();

    expect(contexts, hasLength(6));
    expect(
      contexts.where((c) => c.isRtl).map((c) => c.countryCode),
      <String>['AE'],
    );
  });
}
