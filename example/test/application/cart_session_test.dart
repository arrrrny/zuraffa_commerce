import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/cart/cart_session.dart';
import 'package:zuraffa_commerce_example/src/application/checkout/monetization.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

void main() {
  group('CartSession', () {
    test('builds a fresh journal when none is supplied', () {
      final ctx = ZfaContext.root();
      final session = CartSession(
        monetization: monetizationFrom(MonetizationService.demo(context: ctx)),
        ctx: ctx,
      );

      expect(session, isNotNull);
      expect(session.lines, isEmpty);
    });
  });
}