import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/notifications/notification_center.dart';

void main() {
  ZfaStore rootStore() =>
      ZfaStore(registry: ZfaTypeRegistry([NotificationItem.descriptor]));

  InMemoryZfaStore<NotificationItem> inboxOn(ZfaStore store) =>
      InMemoryZfaStore<NotificationItem>(
        store: store,
        descriptor: NotificationItem.descriptor,
      );

  group('notification center', () {
    test('U39 a shipment tap routes to order detail', () async {
      final routes = <String>[];
      final center = NotificationCenter(
        inbox: inboxOn(rootStore()),
        onNavigate: routes.add,
      );
      final queued = await center.queue(
        kind: 'shipment',
        targetRef: 'order-1',
        title: 'Your order shipped',
      );

      await center.tap(queued.valueOrNull!.notificationId);

      expect(routes, ['/orders/order-1']);
    });

    test('U40 a back-in-stock tap routes to the product page', () async {
      final routes = <String>[];
      final center = NotificationCenter(
        inbox: inboxOn(rootStore()),
        onNavigate: routes.add,
      );
      final queued = await center.queue(
        kind: 'backInStock',
        targetRef: 'trail-shoe',
        title: 'Back in stock',
      );

      await center.tap(queued.valueOrNull!.notificationId);

      expect(routes, ['/product/trail-shoe']);
    });

    test(
      'U41 a second tap on a consumed notification does not navigate',
      () async {
        final routes = <String>[];
        final center = NotificationCenter(
          inbox: inboxOn(rootStore()),
          onNavigate: routes.add,
        );
        final queued = await center.queue(
          kind: 'shipment',
          targetRef: 'order-1',
          title: 'Shipped',
        );
        final id = queued.valueOrNull!.notificationId;

        await center.tap(id);
        await center.tap(id);

        expect(routes, hasLength(1));
      },
    );

    test('U42 dismissing marks read without navigating', () async {
      final routes = <String>[];
      final store = rootStore();
      final center = NotificationCenter(
        inbox: inboxOn(store),
        onNavigate: routes.add,
      );
      final queued = await center.queue(
        kind: 'shipment',
        targetRef: 'order-1',
        title: 'Shipped',
      );
      final id = queued.valueOrNull!.notificationId;

      final dismissed = await center.dismiss(id);

      expect(routes, isEmpty);
      expect(dismissed.valueOrNull?.readAt, isNotNull);
    });
  });
}
