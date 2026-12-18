import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

void main() {
  testWidgets('boots and mounts the home tab of the five-tab shell', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    expect(find.byType(CommerceTabShell), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('Trail Runner'), findsOneWidget);
  });

  testWidgets('selecting a destination mounts that surface', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();

    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('the X-Ray probe reports the mounted route and unregisters', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    expect(ZfaXray.current, isNotNull);
    expect(ZfaXray.current!.routeStack, <String>['/home']);

    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();
    expect(ZfaXray.current!.routeStack, <String>['/cart']);

    // Leaving the app unregisters the probe.
    await tester.pumpWidget(const SizedBox());
    expect(ZfaXray.current, isNull);
  });

  testWidgets('the search tab filters the catalog live', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Search'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'boot');
    await tester.pumpAndSettle();

    expect(find.text('Summit Boot'), findsOneWidget);
    expect(find.text('Trail Runner'), findsNothing);
  });

  testWidgets('the account tab switches the market scope', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AED · AE (RTL)').last);
    await tester.pumpAndSettle();

    final scope = ZfaMarketScope.maybeOf(
      tester.element(find.byType(CommerceTabShell)),
    );
    expect(scope?.currencyCode, 'AED');
    expect(scope?.isRtl, isTrue);
  });

  testWidgets(
    'adding a product twice yields quantity 2 and the doubled total',
    (tester) async {
      await tester.pumpWidget(const ZuraffaCommerceExampleApp());
      await tester.pumpAndSettle();

      final addButton = find.descendant(
        of: find.byKey(const ValueKey<String>('product-SKU-002')),
        matching: find.byIcon(Icons.add_shopping_cart),
      );
      await tester.tap(addButton);
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cart'));
      await tester.pumpAndSettle();

      expect(find.text('x2'), findsOneWidget);
      expect(find.text('Total: 25998 USD'), findsOneWidget);
    },
  );

  testWidgets('the dashboard scenario state drives the home tab', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();
    expect(find.text('Trail Runner'), findsOneWidget);

    await tester.tap(find.text('Dashboard'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<CommerceScenarioState>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('empty').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.text('No products in this scenario'), findsOneWidget);
    expect(find.text('Trail Runner'), findsNothing);
  });

  testWidgets('the market switch re-renders prices', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();
    expect(find.textContaining('129.99 USD'), findsWidgets);

    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('JPY · JP').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.textContaining('1899 JPY'), findsWidgets);
    expect(find.textContaining('USD'), findsNothing);
  });

  testWidgets(
    'the market switch preserves cart lines and re-prices them in TRY',
    (tester) async {
      await tester.pumpWidget(const ZuraffaCommerceExampleApp());
      await tester.pumpAndSettle();

      final addButton = find.descendant(
        of: find.byKey(const ValueKey<String>('product-SKU-002')),
        matching: find.byIcon(Icons.add_shopping_cart),
      );
      await tester.tap(addButton);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cart').last);
      await tester.pumpAndSettle();
      expect(find.text('x1'), findsOneWidget);
      expect(find.text('12999 USD'), findsOneWidget);

      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('TRY · TR').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Cart').last);
      await tester.pumpAndSettle();

      expect(find.text('x1'), findsOneWidget);
      expect(find.text('189999 TRY'), findsOneWidget);
      expect(find.textContaining(' USD'), findsNothing);
    },
  );

  testWidgets('the product detail lists variants with stock badges', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Trail Runner'));
    await tester.pumpAndSettle();

    expect(find.byType(ProductDetailScreen), findsOneWidget);
    // SKU-001 has zero stock: every variant is listed but not addable.
    expect(find.text('Out of stock'), findsWidgets);
    expect(find.byIcon(Icons.add_shopping_cart), findsNothing);
  });

  testWidgets('decrementing a cart line removes it at zero', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    final addButton = find.descendant(
      of: find.byKey(const ValueKey<String>('product-SKU-002')),
      matching: find.byIcon(Icons.add_shopping_cart),
    );
    await tester.tap(addButton);
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cart').last);
    await tester.pumpAndSettle();
    expect(find.text('x2'), findsOneWidget);

    await tester.tap(find.text('x2'));
    await tester.pumpAndSettle();
    expect(find.text('x1'), findsOneWidget);

    await tester.tap(find.text('x1'));
    await tester.pumpAndSettle();
    expect(find.text('Your cart is empty'), findsOneWidget);
  });

  testWidgets('the wishlist heart toggles on a product', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    final tile = find.byKey(const ValueKey<String>('product-SKU-001'));
    final outline = find.descendant(
      of: tile,
      matching: find.byIcon(Icons.favorite_border),
    );
    expect(outline, findsOneWidget);

    await tester.tap(outline);
    await tester.pumpAndSettle();

    expect(
      find.descendant(of: tile, matching: find.byIcon(Icons.favorite)),
      findsOneWidget,
    );
  });

  testWidgets('the support chat sends a buyer message and gets a reply', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.support_agent));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Where is my order?');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('Where is my order?'), findsOneWidget);
    expect(find.text('Thanks - looking into it now.'), findsOneWidget);
  });

  testWidgets('checkout creates exactly one order and clears the cart', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    final addButton = find.descendant(
      of: find.byKey(const ValueKey<String>('product-SKU-002')),
      matching: find.byIcon(Icons.add_shopping_cart),
    );
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cart').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Begin checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Checkout: payment'), findsOneWidget);

    await tester.tap(find.text('Complete order'));
    await tester.pumpAndSettle();

    expect(find.text('Your cart is empty'), findsOneWidget);
    expect(find.text('Last order: ord-1 12999 USD'), findsOneWidget);
    expect(find.text('Complete order'), findsNothing);
  });

  testWidgets('a stock mutation updates the ops view without refresh', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Dashboard').last);
    await tester.pumpAndSettle();

    expect(find.text('SKU-001-USD: 0'), findsOneWidget);

    final restock = find.descendant(
      of: find.widgetWithText(ListTile, 'SKU-001-USD: 0'),
      matching: find.byIcon(Icons.add_box),
    );
    await tester.tap(restock);
    await tester.pumpAndSettle();

    expect(find.text('SKU-001-USD: 1'), findsOneWidget);
  });

  testWidgets('a return claim is submitted for the last order', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    final addButton = find.descendant(
      of: find.byKey(const ValueKey<String>('product-SKU-002')),
      matching: find.byIcon(Icons.add_shopping_cart),
    );
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cart').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Begin checkout'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Complete order'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Return claim'));
    await tester.pumpAndSettle();

    expect(find.text('Claim claim-1 submitted'), findsOneWidget);
  });
}
