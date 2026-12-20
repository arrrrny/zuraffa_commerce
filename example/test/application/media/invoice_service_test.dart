import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/media/invoice_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';

void main() {
  final ctx = ZfaContext.root();
  MediaAsset invoice(String orderId) => MediaAsset.fromTrusted(
    bucket: 'invoices',
    objectKey: '$orderId.pdf',
    contentType: 'application/pdf',
    checksum: '',
    ownerTenantId: 'shopper',
    kind: 'invoicePdf',
  );

  group('invoice service', () {
    // The first four bytes every PDF starts with ("%PDF").
    const pdfMagic = <int>[37, 80, 68, 70];

    test('U37 an existing order\'s invoice downloads as PDF bytes', () async {
      final bucket = InMemoryMediaBucket();
      await bucket.upload(invoice('order-1'), pdfMagic);
      final service = InvoiceService(bucket);

      final result = await service.invoiceFor('order-1', context: ctx);

      expect(result.valueOrNull, pdfMagic);
    });

    test('U38 a missing invoice is a typed failure', () async {
      final service = InvoiceService(InMemoryMediaBucket());

      final result = await service.invoiceFor('order-404', context: ctx);

      expect(result.errorOrNull, isA<AppFailure>());
    });
  });
}
