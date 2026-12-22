import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/notifications/notification_center.dart';
import 'package:zuraffa_commerce_example/src/presentation/notifications/notification_center_view.dart';

import '../support/stores.dart';

void main() {
  testWidgets('the inbox lists notifications, routes a tap once, dismisses', (
    tester,
  ) async {
    final store = registryStore(<ZorphyEntityDescriptor>[
      NotificationItem.descriptor,
    ]);
    final center = NotificationCenter(
      inbox: adapterOn(store, NotificationItem.descriptor),
      onNavigate: (_) {},
    );
    await center.queue(
      kind: 'shipment',
      targetRef: 'o-1',
      title: 'Order o-1 shipped',
    );
    await center.queue(
      kind: 'backInStock',
      targetRef: 'SKU-1',
      title: 'Back in stock',
    );
    final opened = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(center: center, onOpen: opened.add),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Order o-1 shipped'), findsOneWidget);
    expect(find.text('Back in stock'), findsOneWidget);
    expect(find.text('Unread'), findsNWidgets(2));

    await tester.tap(find.text('Order o-1 shipped'));
    await tester.pumpAndSettle();
    expect(opened, <String>['/orders/o-1']);
    expect(find.text('Opened'), findsOneWidget);

    // A consumed notification never navigates a second time.
    await tester.tap(find.text('Order o-1 shipped'));
    await tester.pumpAndSettle();
    expect(opened, <String>['/orders/o-1']);

    await tester.tap(find.byIcon(Icons.done).last);
    await tester.pumpAndSettle();
    expect(find.text('Read'), findsOneWidget);
  });

  testWidgets('an empty inbox says so', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotificationCenterView(
            items: const <NotificationItem>[],
            onTap: (_) {},
            onDismiss: (_) {},
          ),
        ),
      ),
    );

    expect(find.text('No notifications'), findsOneWidget);
  });

  group('target screen', () {
    final product = StoreProduct.fromTrusted(
      sellerId: 'seller-1',
      sku: 'SKU-1',
      handle: 'trail-shoe',
      title: 'Trail Shoe',
      brand: 'Acme',
      category: 'shoes',
      isWishlisted: false,
    );

    testWidgets('an order location shows the order summary', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: NotificationTargetScreen(location: '/orders/o-1'),
        ),
      );

      expect(find.text('Order o-1 is on its way.'), findsOneWidget);
    });

    testWidgets('a known product resolves and can be added', (tester) async {
      final added = <StoreProduct>[];
      await tester.pumpWidget(
        MaterialApp(
          home: NotificationTargetScreen(
            location: '/product/SKU-1',
            products: <StoreProduct>[product],
            onAdd: added.add,
          ),
        ),
      );

      expect(find.text('Trail Shoe'), findsWidgets);
      await tester.tap(find.byIcon(Icons.add_shopping_cart));
      expect(added, <StoreProduct>[product]);
    });

    testWidgets('an unknown target says nothing matches', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: NotificationTargetScreen(location: '/product/missing'),
        ),
      );

      expect(
        find.text('No matching record for /product/missing'),
        findsOneWidget,
      );
      await tester.pumpWidget(
        const MaterialApp(home: NotificationTargetScreen(location: 'odd')),
      );
      expect(find.text('No matching record for odd'), findsOneWidget);
    });

    testWidgets('a one-segment product location has no target', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(home: NotificationTargetScreen(location: '/product')),
      );

      expect(find.text('No matching record for /product'), findsOneWidget);
    });

    testWidgets('a title match resolves after a non-matching product', (
      tester,
    ) async {
      final alpha = StoreProduct.fromTrusted(
        sellerId: 'seller-1',
        sku: 'S-1',
        handle: 'alpha',
        title: 'Alpha',
        brand: 'Acme',
        category: 'shoes',
        isWishlisted: false,
      );
      final beta = StoreProduct.fromTrusted(
        sellerId: 'seller-1',
        sku: 'S-2',
        handle: 'beta',
        title: 'Beta',
        brand: 'Acme',
        category: 'shoes',
        isWishlisted: false,
      );
      await tester.pumpWidget(
        MaterialApp(
          home: NotificationTargetScreen(
            location: '/product/Beta',
            products: <StoreProduct>[alpha, beta],
          ),
        ),
      );

      expect(find.text('Beta'), findsWidgets);
      expect(find.text('Alpha'), findsNothing);
    });
  });
}
