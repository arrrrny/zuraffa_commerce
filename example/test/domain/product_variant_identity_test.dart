import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/product_variant/product_variant.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

void main() {
  test('ProductVariant equality keys on (sellerId, sku, variantId)', () {
    ProductVariant variant(String sku, String variantId) =>
        ProductVariant.fromTrusted(
          sellerId: 'seller-a',
          sku: sku,
          variantId: variantId,
          name: 'Trail Shoe 42',
          price: const ZfaMoney(amountMinor: 12999, currencyCode: 'USD'),
          stock: 3,
        );

    expect(variant('SKU-1', 'V1'), variant('SKU-1', 'V1'));
    expect(variant('SKU-1', 'V1').hashCode, variant('SKU-1', 'V1').hashCode);
    expect(variant('SKU-1', 'V1'), isNot(variant('SKU-2', 'V1')));
    expect(variant('SKU-1', 'V1'), isNot(variant('SKU-1', 'V2')));
  });
}
