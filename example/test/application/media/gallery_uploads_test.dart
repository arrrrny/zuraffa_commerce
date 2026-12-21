import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/application/media/gallery_uploads.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';

void main() {
  test(
    'store keeps the mime type (or the default) and list reads it back',
    () async {
      final uploads = GalleryUploads(
        bucket: InMemoryMediaBucket(),
        tenantId: 'merchant-1',
      );

      final typed = await uploads.store(
        name: 'shoe.png',
        mimeType: 'image/png',
        bytes: <int>[1, 2, 3],
      );
      final defaulted = await uploads.store(
        name: 'note.bin',
        mimeType: null,
        bytes: <int>[4],
      );

      expect(typed.valueOrNull?.contentType, 'image/png');
      expect(typed.valueOrNull?.objectKey, 'shoe.png');
      expect(typed.valueOrNull?.ownerTenantId, 'merchant-1');
      expect(defaulted.valueOrNull?.contentType, 'application/octet-stream');
      expect((await uploads.list()).valueOrNull, <String>[
        'note.bin',
        'shoe.png',
      ]);
    },
  );
}
