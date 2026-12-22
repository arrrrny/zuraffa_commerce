import 'package:zuraffa_commerce/commerce.dart';

import '../../domain/domain.dart';
import '../../infrastructure/media/media_bucket.dart';
import 'return_photo_service.dart' show FilePickPort;

/// Merchant gallery storage: picks one image, uploads it into the media
/// bucket under the merchant's tenant namespace and lists what is stored.
final class GalleryService {
  GalleryService({
    required this.bucket,
    required this.picker,
    required this.tenantId,
  });

  static const String bucketName = 'gallery';

  final MediaBucketPort bucket;
  final FilePickPort picker;
  final String tenantId;

  Future<Result<List<String>, AppFailure>> list(ZfaContext context) async {
    context.throwIfCancelled();
    return bucket.list(bucketName, ownerTenantId: tenantId);
  }

  /// Uploads the picked image; [Ok] carrying `null` means the pick was
  /// cancelled.
  Future<Result<MediaAsset?, AppFailure>> upload(ZfaContext context) async {
    context.throwIfCancelled();
    final picked = await picker.pick();
    context.throwIfCancelled();
    switch (picked) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        if (value == null) return const Ok<MediaAsset?, AppFailure>(null);
        final uploaded = await bucket.upload(
          MediaAsset.fromTrusted(
            bucket: bucketName,
            objectKey: value.file.name,
            contentType: value.file.mimeType ?? 'application/octet-stream',
            checksum: '',
            ownerTenantId: tenantId,
            kind: 'galleryImage',
          ),
          value.bytes,
        );
        switch (uploaded) {
          case Err(:final failure):
            return Err(failure);
          case Ok(:final value):
            return Ok(value);
        }
    }
  }
}
