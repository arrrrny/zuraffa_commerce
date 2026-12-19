import 'package:zuraffa_commerce/commerce.dart';

import '../../domain/domain.dart';
import '../../infrastructure/media/media_bucket.dart';

/// Merchant gallery operations over [MediaBucketPort].
///
/// The upload surface is presentation-only; the archetype is constructed here,
/// in the application layer, so the widget never touches a boundary
/// constructor (ZFA004).
final class GalleryUploads {
  GalleryUploads({required this.bucket, required this.tenantId});

  final MediaBucketPort bucket;
  final String tenantId;

  /// Stores [bytes] as a gallery image under the merchant's namespace.
  Future<Result<MediaAsset, AppFailure>> store({
    required String name,
    required String? mimeType,
    required List<int> bytes,
  }) => bucket.upload(
    MediaAsset.fromTrusted(
      bucket: 'gallery',
      objectKey: name,
      contentType: mimeType ?? 'application/octet-stream',
      checksum: '',
      ownerTenantId: tenantId,
      kind: 'galleryImage',
    ),
    bytes,
  );

  /// Every gallery object the merchant namespace holds.
  Future<Result<List<String>, AppFailure>> list() =>
      bucket.list('gallery', ownerTenantId: tenantId);
}
