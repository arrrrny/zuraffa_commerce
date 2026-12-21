import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/media/gallery_uploads.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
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

  test('a null mime type stores the octet-stream default', () async {
    final uploads = GalleryUploads(
      bucket: InMemoryMediaBucket(),
      tenantId: 'merchant',
    );

    final stored = await uploads.store(
      name: 'blob.bin',
      mimeType: null,
      bytes: <int>[7, 8],
    );

    final asset = stored.valueOrNull;
    expect(asset?.contentType, 'application/octet-stream');
    expect(asset?.bucket, 'gallery');
    expect(asset?.objectKey, 'blob.bin');
    expect(asset?.ownerTenantId, 'merchant');
    expect(asset?.kind, 'galleryImage');
  });

  test('a stored image is listed in the merchant namespace only', () async {
    final bucket = InMemoryMediaBucket();
    final merchant = GalleryUploads(bucket: bucket, tenantId: 'merchant');
    final other = GalleryUploads(bucket: bucket, tenantId: 'other');

    await merchant.store(
      name: 'logo.png',
      mimeType: 'image/png',
      bytes: <int>[1, 2, 3],
    );
    await other.store(
      name: 'hidden.png',
      mimeType: 'image/png',
      bytes: <int>[4],
    );

    expect((await merchant.list()).valueOrNull, <String>['logo.png']);
    expect((await other.list()).valueOrNull, <String>['hidden.png']);
  });

  test('a bucket failure surfaces from store', () async {
    final uploads = GalleryUploads(
      bucket: InMemoryMediaBucket(
        failWith: () => AppFailure.storage(message: 'disk full'),
      ),
      tenantId: 'merchant',
    );

    expect(
      await uploads.store(
        name: 'logo.png',
        mimeType: 'image/png',
        bytes: <int>[1],
      ),
      isA<Err<MediaAsset, AppFailure>>(),
    );
  });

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
