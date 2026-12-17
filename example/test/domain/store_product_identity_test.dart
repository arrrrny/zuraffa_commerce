import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/store_product/store_product.dart';

void main() {
  test('StoreProduct equality keys on (sellerId, sku)', () {
    StoreProduct product(String seller) => StoreProduct.fromTrusted(
      sellerId: seller,
      sku: 'SKU-1',
      handle: 'trail-shoe',
      title: 'Trail Shoe',
      brand: 'Acme',
      category: 'shoes',
      isWishlisted: false,
    );

    expect(product('seller-a'), product('seller-a'));
    expect(product('seller-a').hashCode, product('seller-a').hashCode);
    expect(product('seller-a'), isNot(product('seller-b')));
  });
}
