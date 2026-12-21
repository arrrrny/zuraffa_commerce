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
  })
  boot() {
    final root = registryStore(<ZorphyEntityDescriptor>[
      NotificationItem.descriptor,
    ]);
    final inbox = adapterOn<NotificationItem>(
      root,
      NotificationItem.descriptor,
    );
    return (
      center: NotificationCenter(inbox: inbox, onNavigate: (_) {}),
      inbox: inbox,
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
    final routes = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        home: NotificationCenterScreen(
          center: app.center,
          onOpen: routes.add,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Shipped'), findsOneWidget);
    expect(find.text('Back in stock'), findsOneWidget);

    await tester.tap(find.text('Shipped'));
    await tester.pumpAndSettle();
    expect(routes, <String>['/orders/o-1']);

    // A consumed notification never navigates twice.
    await tester.tap(find.text('Shipped'));
    await tester.pumpAndSettle();
    expect(routes, <String>['/orders/o-1']);

    expect(find.byIcon(Icons.done), findsNWidgets(2));
    await tester.tap(find.byIcon(Icons.done).last);
    await tester.pumpAndSettle();

    expect(find.text('Read'), findsOneWidget);
    expect(routes, <String>['/orders/o-1']);
  });

  test('S8b an inbox read failure is a typed error from the center', () async {
    final app = boot();
    final center = NotificationCenter(
      inbox: FailingStore<NotificationItem>(app.inbox, failReadAll: true),
      onNavigate: (_) {},
    );

    final read = await center.inbox.readAll();

    expect(read.errorOrNull?.message, 'disk full');
  });

  test('S8c a tap whose write fails is a typed error and does not navigate',
      () async {
    final root = registryStore(<ZorphyEntityDescriptor>[
      NotificationItem.descriptor,
    ]);
    final inbox = adapterOn<NotificationItem>(
      root,
      NotificationItem.descriptor,
    );
    await NotificationCenter(
      inbox: inbox,
      onNavigate: (_) {},
    ).queue(kind: 'shipment', targetRef: 'o-1', title: 'Shipped');
    final routes = <String>[];
    final center = NotificationCenter(
      inbox: FailingStore<NotificationItem>(inbox, failUpsert: true),
      onNavigate: routes.add,
    );

    final tapped = await center.tap('n-0');

    expect(tapped.errorOrNull?.message, 'disk full');
    expect(routes, isEmpty);
  });
}
