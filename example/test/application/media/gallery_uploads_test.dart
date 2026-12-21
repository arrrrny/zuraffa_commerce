import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/media/gallery_uploads.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';

void main() {
  test('store writes a gallery image and list reads it back', () async {
    final bucket = InMemoryMediaBucket();
    final uploads = GalleryUploads(bucket: bucket, tenantId: 'merchant-1');

    final stored = await uploads.store(
      name: 'hero.png',
      mimeType: 'image/png',
      bytes: <int>[1, 2, 3],
    );

    expect(stored.valueOrNull?.objectKey, 'hero.png');
    expect(stored.valueOrNull?.contentType, 'image/png');
    expect(stored.valueOrNull?.ownerTenantId, 'merchant-1');
    expect((await uploads.list()).valueOrNull, <String>['hero.png']);
  });

  test('a null mime type falls back to the octet stream', () async {
    final uploads = GalleryUploads(
      bucket: InMemoryMediaBucket(),
      tenantId: 'merchant-1',
    );

    final stored = await uploads.store(
      name: 'raw.bin',
      mimeType: null,
      bytes: <int>[7],
    );

    expect(stored.valueOrNull?.contentType, 'application/octet-stream');
  });

  test('a failed bucket upload is a typed Err', () async {
    final uploads = GalleryUploads(
      bucket: InMemoryMediaBucket(
        failWith: () => AppFailure.storage(message: 'bucket offline'),
      ),
      tenantId: 'merchant-1',
    );

    final stored = await uploads.store(
      name: 'hero.png',
      mimeType: 'image/png',
      bytes: <int>[1],
    );

    expect(stored.errorOrNull?.message, 'bucket offline');
  });
}
