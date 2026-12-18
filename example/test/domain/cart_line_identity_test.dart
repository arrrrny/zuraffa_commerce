import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/cart_line/cart_line.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

void main() {
  test('CartLine equality keys on (cartId, variantKey)', () {
    CartLine line(String cart, String variant) => CartLine.fromTrusted(
      cartId: cart,
      variantKey: variant,
      quantity: 1,
      unitPrice: const ZfaMoney(amountMinor: 12999, currencyCode: 'USD'),
    );

    expect(line('c1', 'v1'), line('c1', 'v1'));
    expect(line('c1', 'v1').hashCode, line('c1', 'v1').hashCode);
    expect(line('c1', 'v1'), isNot(line('c2', 'v1')));
    expect(line('c1', 'v1'), isNot(line('c1', 'v2')));
  });
}
