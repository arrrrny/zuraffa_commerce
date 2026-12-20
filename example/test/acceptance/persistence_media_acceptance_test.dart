import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/media/invoice_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/checkout_journal.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/media_outbox.dart';

void main() {
  final ctx = ZfaContext.root();
  MediaAsset asset(String key, {String tenant = 'merchant-1'}) =>
      MediaAsset.fromTrusted(
        bucket: 'gallery',
        objectKey: key,
        contentType: 'image/png',
        checksum: '',
        ownerTenantId: tenant,
        kind: 'galleryImage',
      );

  test('A8 WAL and outbox entries replay after a restart and the WAL '
      'finishes once', () async {
    final storage = InMemoryJournalStorage();
    final completed = <String>{};
    var executions = 0;

    final journal = CheckoutJournal(
      journal: ZfaWalJournal(storage),
      completed: completed,
    );
    await journal.enqueue('checkout', {'orderId': 'o-1'});
    await journal.replay((record) async {
      executions++;
      completed.add(record.recordId);
    });

    // Restart: a fresh process over the same journal.
    final restarted = CheckoutJournal(
      journal: ZfaWalJournal(storage),
      completed: completed,
    );
    final reruns = await restarted.replay((_) async => executions++);

    expect(executions, 1);
    expect(reruns, 0);
    expect(await restarted.journal.readUncommitted(), isEmpty);
  });

  test('A9 an uploaded gallery image reads back byte-identical under the '
      'merchant namespace', () async {
    final bucket = InMemoryMediaBucket();
    final bytes = List<int>.generate(64, (i) => i);

    final uploaded = await bucket.upload(asset('hero.png'), bytes);
    final readBack = await bucket.download(uploaded.valueOrNull!);

    expect(readBack.valueOrNull, bytes);
    expect(
      (await bucket.list('gallery', ownerTenantId: 'merchant-1')).valueOrNull,
      ['hero.png'],
    );
  });

  test('A10 an order invoice downloads as a PDF asset', () async {
    final bucket = InMemoryMediaBucket();
    final pdf = <int>[37, 80, 68, 70, 45];
    await bucket.upload(
      MediaAsset.fromTrusted(
        bucket: 'invoices',
        objectKey: 'o-1.pdf',
        contentType: 'application/pdf',
        checksum: '',
        ownerTenantId: 'shopper',
        kind: 'invoicePdf',
      ),
      pdf,
    );

    final invoice = await InvoiceService(bucket)
        .invoiceFor('o-1', context: ctx);

    expect(invoice.valueOrNull, pdf);
  });

  test('A11 an unreachable bucket yields a typed failure and the outbox '
      'keeps the op', () async {
    final journal = ZfaWalJournal(InMemoryJournalStorage());
    final outbox = MediaOutbox(journal);
    await outbox.enqueue('upload-gallery', {'key': 'k1'});
    final bucket = InMemoryMediaBucket(
      failWith: () => AppFailure.storage(message: 'endpoint unreachable'),
    );

    final uploaded = await bucket.upload(asset('k1'), [1, 2]);
    final drained = await outbox.drain((record) async {
      final result = await bucket.upload(asset(record.recordId), <int>[1, 2]);
      if (result.errorOrNull case final failure?) throw failure;
    });

    expect(uploaded.errorOrNull, isA<AppFailure>());
    expect(drained.sent, 0);
    expect(drained.lastFailure, isA<AppFailure>());
    expect(await journal.readUncommitted(), hasLength(1));
  });
}
