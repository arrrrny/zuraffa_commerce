import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/plugins.dart' hide StoreProduct;
import 'package:zuraffa_commerce_example/src/application/media/return_photo_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/files/catalog_csv_importer.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/messaging/support_chat.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/notifications/notification_center.dart';

import '../support/stores.dart';

final class _FixedPicker implements FilePickPort {
  _FixedPicker(this.file);

  final PickedFile? file;

  @override
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>>
  pick() async {
    final picked = file;
    if (picked == null) {
      return const Ok<({PickedFile file, List<int> bytes})?, AppFailure>(null);
    }
    return Ok((file: picked, bytes: <int>[9, 8, 7]));
  }
}

void main() {
  final ctx = ZfaContext.root();
  ZfaStore rootStore(List<ZorphyEntityDescriptor> descriptors) =>
      registryStore(descriptors);

  test(
    'A13 notification taps route shipment to order and stock to product',
    () async {
      final routes = <String>[];
      final center = NotificationCenter(
        inbox: InMemoryZfaStore<NotificationItem>(
          store: rootStore([NotificationItem.descriptor]),
          descriptor: NotificationItem.descriptor,
        ),
        onNavigate: routes.add,
      );
      final shipment = await center.queue(
        kind: 'shipment',
        targetRef: 'o-1',
        title: 'Shipped',
      );
      final stock = await center.queue(
        kind: 'backInStock',
        targetRef: 'trail-shoe',
        title: 'Back in stock',
      );

      await center.tap(shipment.valueOrNull!.notificationId);
      await center.tap(stock.valueOrNull!.notificationId);

      expect(routes, ['/orders/o-1', '/product/trail-shoe']);
    },
  );

  test('A14 a support message echoes and accepts a reaction', () async {
    final chat = SupportChat(
      messages: InMemoryZfaStore<SupportMessage>(
        store: rootStore([SupportMessage.descriptor]),
        descriptor: SupportMessage.descriptor,
      ),
    );
    final seen = <String>[];
    final sub = chat.messagesFor('thread-1').listen((m) => seen.add(m.body));

    final sent = await chat.send('thread-1', 'where is my order?');
    await chat.send('thread-1', 'looking into it', authorRole: 'support');
    final reacted = await chat.react(
      'thread-1',
      sent.valueOrNull!.messageId,
      '👍',
    );
    await Future<void>.delayed(Duration.zero);

    expect(seen, ['where is my order?', 'looking into it']);
    expect(reacted.valueOrNull?.reactions, ['👍']);
    await sub.cancel();
  });

  test(
    'A15 CSV import adds valid rows and reports malformed rows per row',
    () async {
      final products = InMemoryZfaStore<StoreProduct>(
        store: rootStore([StoreProduct.descriptor]),
        descriptor: StoreProduct.descriptor,
      );
      final importer = CatalogCsvImporter(products: products);

      final report = await importer.import(
        'sku,title,brand,category,handle\n'
        's1,Shoe A,Acme,shoes,shoe-a\n'
        'bad-row\n'
        's2,Shoe B,Acme,shoes,shoe-b',
      );

      expect(report.valueOrNull?.imported, 2);
      expect(report.valueOrNull?.errors.single.row, 3);
      expect((await products.readAll()).valueOrNull, hasLength(2));
    },
  );

  test(
    'A16 an attached return photo is stored and linked to the claim',
    () async {
      final bucket = InMemoryMediaBucket();
      final service = ReturnPhotoService(
        bucket: bucket,
        picker: _FixedPicker(
          PickedFile.fromTrusted(
            path: '/tmp/claim.png',
            name: 'claim.png',
            size: 3,
            mimeType: 'image/png',
          ),
        ),
        tenantId: 'shopper',
      );

      final attached = await service.attach(
        orderId: 'o-1',
        claimId: 'c-1',
        context: ctx,
      );

      final photo = attached.valueOrNull!.photo!;
      expect(photo.objectKey, 'o-1/c-1/claim.png');
      expect((await bucket.download(photo)).valueOrNull, [9, 8, 7]);
    },
  );
}
