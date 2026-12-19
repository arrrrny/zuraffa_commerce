import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/app.dart';

Future<void> _addProduct(WidgetTester tester) async {
  final addButton = find.descendant(
    of: find.byKey(const ValueKey<String>('product-SKU-002')),
    matching: find.byIcon(Icons.add_shopping_cart),
  );
  await tester.tap(addButton);
  await tester.pumpAndSettle();
}

Future<void> _openCart(WidgetTester tester) async {
  await tester.tap(find.text('Cart').last);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a declined 3DS stays resumable and a retry places the order', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();
    await _addProduct(tester);
    await _openCart(tester);

    await tester.tap(find.text('Begin checkout'));
    await tester.pumpAndSettle();
    expect(find.text('3-D Secure'), findsOneWidget);
    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();

    expect(find.text('The 3DS challenge was declined.'), findsOneWidget);
    expect(find.text('Retry checkout'), findsOneWidget);
    expect(find.text('Last order: order-co-1 12999 USD'), findsNothing);

    await tester.tap(find.text('Retry checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Last order: order-co-1 12999 USD'), findsOneWidget);
  });

  testWidgets(
    'the Zuraffa Plus promo is locked until the membership is bought',
    (tester) async {
      await tester.pumpWidget(const ZuraffaCommerceExampleApp());
      await tester.pumpAndSettle();
      await _addProduct(tester);
      await _openCart(tester);

      await tester.tap(find.text('Apply Zuraffa Plus promo'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Begin checkout'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve'));
      await tester.pumpAndSettle();

      expect(find.text('Zuraffa Plus members only.'), findsOneWidget);
      expect(find.text('Zuraffa Plus promo unlocked'), findsNothing);

      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Subscribe'));
      await tester.pumpAndSettle();
      expect(find.text('Active membership'), findsOneWidget);

      await _openCart(tester);
      await tester.tap(find.text('Retry checkout'));
      await tester.pumpAndSettle();

      expect(find.text('Zuraffa Plus promo unlocked'), findsOneWidget);
    },
  );

  testWidgets('a cancelled checkout does not poison the next one', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();
    await _addProduct(tester);
    await _openCart(tester);

    await tester.tap(find.text('Begin checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Begin checkout'), findsOneWidget);

    await tester.tap(find.text('Begin checkout'));
    await tester.pumpAndSettle();

    expect(find.text('3-D Secure'), findsOneWidget);
    expect(find.text('This checkout was cancelled.'), findsNothing);
  });

  testWidgets('Cancel checkout is disabled while the checkout runs', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();
    await _addProduct(tester);
    await _openCart(tester);

    await tester.tap(find.text('Begin checkout'));
    await tester.pumpAndSettle();

    final whileRunning = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Cancel checkout'),
    );
    expect(whileRunning.onPressed, isNull);

    await tester.tap(find.text('Decline'));
    await tester.pumpAndSettle();

    final afterRun = tester.widget<TextButton>(
      find.widgetWithText(TextButton, 'Cancel checkout'),
    );
    expect(afterRun.onPressed, isNotNull);
  });

  testWidgets('a checkout redeems the gift card the shopper opted into', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();
    await _addProduct(tester);
    await _openCart(tester);

    await tester.tap(find.text('Redeem gift card in checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Approve'));
    await tester.pumpAndSettle();

    expect(find.textContaining('2500 credited'), findsOneWidget);
    expect(find.text('Your cart is empty'), findsOneWidget);
  });
}
