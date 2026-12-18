import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';

void main() {
  MediaAsset asset(
    String key, {
    String tenant = 'shopper',
    String bucket = 'gallery',
  }) => MediaAsset.fromTrusted(
    bucket: bucket,
    objectKey: key,
    contentType: 'image/png',
    checksum: '',
    ownerTenantId: tenant,
    kind: 'galleryImage',
  );

  group('media bucket', () {
    test('U32 upload then download is byte-identical', () async {
      final bucket = InMemoryMediaBucket();
      final bytes = List<int>.generate(256, (i) => i);

      final uploaded = await bucket.upload(asset('a.png'), bytes);
      final downloaded = await bucket.download(uploaded.valueOrNull!);

      expect(downloaded.valueOrNull, bytes);
    });

    test('U33 listing with a prefix returns only matching keys', () async {
      final bucket = InMemoryMediaBucket();
      await bucket.upload(asset('p/a.png'), [1]);
      await bucket.upload(asset('p/b.png'), [2]);
      await bucket.upload(asset('q/c.png'), [3]);

      final listed = await bucket.list(
        'gallery',
        ownerTenantId: 'shopper',
        prefix: 'p/',
      );

      expect(listed.valueOrNull, unorderedEquals(['p/a.png', 'p/b.png']));
    });

    test('U34 a transport error maps to a typed storage failure', () async {
      final bucket = InMemoryMediaBucket(
        failWith: () => AppFailure.storage(message: 'socket closed'),
      );

      final uploaded = await bucket.upload(asset('a.png'), [1]);

      expect(uploaded.errorOrNull, isA<AppFailure>());
      expect(uploaded.errorOrNull?.message, contains('socket closed'));
    });

    test('U35 a failed upload leaves no asset reference behind', () async {
      final bucket = InMemoryMediaBucket(
        failWith: () => AppFailure.storage(message: 'quota exceeded'),
      );
      final ref = asset('a.png');

      await bucket.upload(ref, [1]);
      final downloaded = await bucket.download(ref);

      expect(downloaded.errorOrNull, isNotNull);
      expect(
        (await bucket.list('gallery', ownerTenantId: 'shopper')).valueOrNull,
        isEmpty,
      );
    });

    test('U36 objects are scoped to the owning tenant', () async {
      final bucket = InMemoryMediaBucket();
      final shopperAsset = asset('shared.png', tenant: 'shopper');
      final adminAsset = asset('shared.png', tenant: 'admin');

      await bucket.upload(shopperAsset, [1, 1]);
      await bucket.upload(adminAsset, [2, 2]);

      expect((await bucket.download(shopperAsset)).valueOrNull, [1, 1]);
      expect((await bucket.download(adminAsset)).valueOrNull, [2, 2]);
    });
  });
}
