import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/notifications/notification_center.dart';
import 'package:zuraffa_commerce_example/src/presentation/notifications/notification_center_view.dart';

import '../../support/stores.dart';

void main() {
  ({
    NotificationCenter center,
    ZfaStoreAdapter<NotificationItem> inbox,
    List<String> routes,
  })
  boot() {
    final root = registryStore(<ZorphyEntityDescriptor>[
      NotificationItem.descriptor,
    ]);
    final inbox = adapterOn<NotificationItem>(
      root,
      NotificationItem.descriptor,
    );
    final routes = <String>[];
    return (
      center: NotificationCenter(inbox: inbox, onNavigate: routes.add),
      inbox: inbox,
      routes: routes,
    );
  }

  testWidgets('S8 a notification taps through once and is dismissable', (
    tester,
  ) async {
    final app = boot();
    await app.center.queue(
      kind: 'shipment',
      targetRef: 'o-1',
      title: 'Shipped',
    );
    await app.center.queue(
      kind: 'backInStock',
      targetRef: 'sku-9',
      title: 'Back in stock',
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: NotificationCenterView(center: app.center, inbox: app.inbox),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shipped'), findsOneWidget);
    expect(find.text('Back in stock'), findsOneWidget);

    await tester.tap(find.text('Shipped'));
    await tester.pumpAndSettle();
    expect(app.routes, <String>['/orders/o-1']);

    // A consumed notification never navigates twice.
    await tester.tap(find.text('Shipped'));
    await tester.pumpAndSettle();
    expect(app.routes, <String>['/orders/o-1']);

    final dismiss = find.byTooltip('Mark read');
    expect(dismiss, findsNWidgets(2));
    await tester.tap(dismiss.first);
    await tester.pumpAndSettle();

    expect(find.byTooltip('Mark read'), findsOneWidget);
    expect(app.routes, <String>['/orders/o-1']);
  });
}
