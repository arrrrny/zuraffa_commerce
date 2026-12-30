import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/plugins.dart'
    show
        InMemorySubscriptionStore,
        Product,
        PurchaseException,
        PurchaseService,
        ScriptedPurchasePort,
        SubscriptionService;
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/application/checkout/monetization.dart'
    show MonetizationService;

/// A monetization whose gift-card purchase fails, so `_buyGiftCard` takes the
/// failure branch and shows `failure.message` (commerce_tab_shell_state:244).
MonetizationService _failingMonetization() => MonetizationService(
      purchases: PurchaseService(
        port: ScriptedPurchasePort(failure: PurchaseException.cancelled()),
      ),
      subscriptions: SubscriptionService(
        store: InMemorySubscriptionStore(
          products: <Product>[
            Product.fromTrusted(
              id: 'plus-entitlement',
              storeId: MonetizationService.zuraffaPlusProductId,
              title: 'Zuraffa Plus',
              description: 'VIP membership',
              priceMicros: 9990000,
              currency: 'USD',
              period: 'P1M',
            ),
          ],
        ),
        now: () => 1700000000000,
      ),
      userId: 'cust-1',
    );

void main() {
  testWidgets('buying a gift card from the account tab runs the redemption', (
    tester,
  ) async {
    await tester.pumpWidget(MaterialApp(home: CommerceTabShell()));
    await tester.pumpAndSettle();

    // Switch to the account/profile tab (tab 5), where the gift-card action lives.
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    // The gift-card ListTile's trailing "Buy $25" button calls
    // CommerceTabShellState._buyGiftCard, which runs the redemption and shows
    // the result snackbar (success branch). This exercises the
    // _buyGiftCard credit string (commerce_tab_shell_state.dart:245).
    final buyButton = find.descendant(
      of: find.widgetWithText(ListTile, 'Gift card'),
      matching: find.text('Buy \$25'),
    );
    await tester.tap(buyButton);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsOneWidget);
    expect(find.textContaining('Credited'), findsOneWidget);
  });

  testWidgets('a failed gift-card redemption shows the failure message', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(home: CommerceTabShell(monetization: _failingMonetization())),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    final buyButton = find.descendant(
      of: find.widgetWithText(ListTile, 'Gift card'),
      matching: find.text('Buy \$25'),
    );
    await tester.tap(buyButton);
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.byType(SnackBar), findsOneWidget);
    // The failure branch shows failure.message, not the credit string, so
    // _buyGiftCard's failure?.message (commerce_tab_shell_state.dart:244) ran.
    expect(find.textContaining('Credited'), findsNothing);
  });
}
