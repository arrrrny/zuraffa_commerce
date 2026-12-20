import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce_example/app.dart';

import '../support/pump_app.dart';

/// One end-to-end purchase walk: storefront -> PDP -> cart -> WAL checkout ->
/// 3DS challenge -> IAP/subscription -> resumed checkout.
///
/// The separate suites pin each leg; this one proves the legs compose in a
/// single app session with zero `go_router`, `get_it` or `provider`.
void main() {
  testWidgets(
    'the full purchase flow composes: storefront, PDP, cart, WAL checkout, '
    '3DS, subscription and the resumed order',
    (tester) async {
      await pumpExampleApp(tester);

      // Storefront: the home tab lists the catalog.
      expect(find.text('Trail Runner'), findsOneWidget);

      // PDP: open the product detail and add a variant from there.
      await tester.tap(find.byKey(const ValueKey<String>('product-SKU-002')));
      await tester.pumpAndSettle();
      expect(find.byType(ProductDetailScreen), findsOneWidget);
      await tester.tap(
        find
            .descendant(
              of: find.byType(ProductDetailScreen),
              matching: find.byIcon(Icons.add_shopping_cart),
            )
            .first,
      );
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();

      // Cart: the added line is priced, then opt into the gift card and the
      // Plus promo before checkout.
      await tester.tap(find.text('Cart').last);
      await tester.pumpAndSettle();
      expect(find.text('Total: 12999 USD'), findsOneWidget);
      await tester.tap(find.text('Redeem gift card in checkout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply Zuraffa Plus promo'));
      await tester.pumpAndSettle();

      // WAL checkout: reserve commits, payment opens the 3DS challenge, and
      // the grant step redeems the gift card before the Plus gate refuses it.
      await tester.tap(find.text('Begin checkout'));
      await tester.pumpAndSettle();
      expect(find.text('3-D Secure'), findsOneWidget);
      expect(
        find.text('Bank page: https://acs.example.test/3ds/co-1'),
        findsOneWidget,
      );
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();

      expect(find.text('Zuraffa Plus members only.'), findsOneWidget);
      // The journaled checkout is still resumable at the payment step.
      expect(find.text('Checkout: payment · WAL-backed'), findsOneWidget);
      expect(find.text('Retry checkout'), findsOneWidget);

      // IAP/subscription: buy the membership from the account surface.
      await tester.tap(find.text('Account').last);
      await tester.pumpAndSettle();
      expect(find.text('Not subscribed'), findsOneWidget);
      await tester.tap(find.text('Subscribe'));
      await tester.pumpAndSettle();
      expect(find.text('Active membership'), findsOneWidget);

      // Resume: the committed payment step is not re-run (no second 3DS
      // challenge); the grant step passes the gate and places the order.
      await tester.tap(find.text('Cart').last);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Retry checkout'));
      await tester.pumpAndSettle();

      expect(find.text('3-D Secure'), findsNothing);
      expect(find.text('Your cart is empty'), findsOneWidget);
      expect(find.text('Last order: order-co-1 12999 USD'), findsOneWidget);
      expect(find.text('Zuraffa Plus promo unlocked'), findsOneWidget);
      // The grant's gift-card entitlement is the same one, credited once.
      expect(find.textContaining('2500 credited'), findsOneWidget);
      await tester.tap(find.text('Account').last);
      await tester.pumpAndSettle();
      expect(find.text('Balance 2500 minor units'), findsOneWidget);
    },
  );
}
