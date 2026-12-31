import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

import 'package:zuraffa_commerce_example/src/application/cart/cart_session.dart';
import 'package:zuraffa_commerce_example/src/application/checkout/monetization.dart';

void main() {
  test('CartSession builds with a default in-memory WAL journal', () {
    final ctx = ZfaContext.root();
    final monetization = monetizationFrom(
      MonetizationService.demo(context: ctx),
    );

    final cart = CartSession(monetization: monetization, ctx: ctx);

    expect(cart, isNotNull);
  });
}
