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

    test('U44 a broken inbox is a typed failure', () async {
      final backing = inboxOn(rootStore());
      final queued = await NotificationCenter(
        inbox: backing,
        onNavigate: (_) {},
      ).queue(kind: 'shipment', targetRef: 'o-1', title: 't');
      final id = queued.valueOrNull!.notificationId;
      final brokenRead = NotificationCenter(
        inbox: _BrokenInbox(backing, failReads: true),
        onNavigate: (_) {},
      );
      final brokenWrite = NotificationCenter(
        inbox: _BrokenInbox(backing, failWrites: true),
        onNavigate: (_) {},
      );

      expect((await brokenRead.tap(id)).errorOrNull, isA<AppFailure>());
      expect((await brokenRead.dismiss(id)).errorOrNull, isA<AppFailure>());
      expect(
        (await brokenWrite.queue(
          kind: 'k',
          targetRef: 'r',
          title: 't',
        )).errorOrNull,
        isA<AppFailure>(),
      );
      expect((await brokenWrite.tap(id)).errorOrNull, isA<AppFailure>());
      expect((await brokenWrite.dismiss(id)).errorOrNull, isA<AppFailure>());
    });

    test('U44 tapping or dismissing a missing notification is a typed '
        'failure', () async {
      final center = NotificationCenter(
        inbox: inboxOn(rootStore()),
        onNavigate: (_) {},
      );

      expect((await center.tap('missing')).errorOrNull, isA<AppFailure>());
      expect((await center.dismiss('missing')).errorOrNull, isA<AppFailure>());
    });
  });
}

final class _BrokenInbox implements ZfaStoreAdapter<NotificationItem> {
  _BrokenInbox(this._reads, {this.failReads = false, this.failWrites = false});

  final ZfaStoreAdapter<NotificationItem> _reads;
  final bool failReads;
  final bool failWrites;

  @override
  ZorphyEntityDescriptor<NotificationItem> get descriptor => _reads.descriptor;

  @override
  Future<Result<NotificationItem?, AppFailure>> read(Object key) async =>
      failReads
      ? Err(AppFailure.storage(message: 'read broke'))
      : _reads.read(key);

  @override
  Future<Result<NotificationItem, AppFailure>> upsert(
    NotificationItem entity,
  ) async => failWrites
      ? Err(AppFailure.storage(message: 'write broke'))
      : _reads.upsert(entity);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
