import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';

/// Fetches an order's invoice PDF from the media bucket.
final class InvoiceService {
  InvoiceService(this.bucket);

  final MediaBucketPort bucket;

  Future<Result<List<int>, AppFailure>> invoiceFor(
    String orderId, {
    String tenantId = 'shopper',
    required ZfaContext context,
  }) => bucket.download(
    MediaAsset.fromTrusted(
      bucket: 'invoices',
      objectKey: '$orderId.pdf',
      contentType: 'application/pdf',
      checksum: '',
      ownerTenantId: tenantId,
      kind: 'invoicePdf',
    ),
  );
}
