import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/plugins.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';

/// The file picker seam: answers the picked file and its bytes, `null` when
/// the user cancels, or a typed failure.
abstract interface class FilePickPort {
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>> pick();
}

/// Attaches a picked photo to a return claim by storing it in the bucket
/// under the claim's key.
final class ReturnPhotoService {
  ReturnPhotoService({
    required this.bucket,
    required this.picker,
    required this.tenantId,
  });

  final MediaBucketPort bucket;
  final FilePickPort picker;
  final String tenantId;

  Future<Result<({MediaAsset? photo}), AppFailure>> attach({
    required String orderId,
    required String claimId,
    required ZfaContext context,
  }) async {
    final picked = await picker.pick();
    switch (picked) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        if (value == null) {
          return const Ok<({MediaAsset? photo}), AppFailure>((photo: null));
        }
        final asset = MediaAsset.fromTrusted(
          bucket: 'claims',
          objectKey: '$orderId/$claimId/${value.file.name}',
          contentType: value.file.mimeType ?? 'application/octet-stream',
          checksum: '',
          ownerTenantId: tenantId,
          kind: 'returnClaimPhoto',
        );
        final uploaded = await bucket.upload(asset, value.bytes);
        switch (uploaded) {
          case Err(:final failure):
            return Err(failure);
          case Ok(:final value):
            return Ok((photo: value));
        }
    }
  }
}
