import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/plugins.dart';
import 'package:zuraffa_commerce_example/src/application/media/gallery_uploads.dart';
import 'package:zuraffa_commerce_example/src/application/media/return_photo_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';
import 'package:zuraffa_commerce_example/src/presentation/dashboard/gallery_upload_view.dart';

final PickedFile _hero = PickedFile.fromTrusted(
  path: '/tmp/hero.png',
  name: 'hero.png',
  size: 3,
  mimeType: 'image/png',
);

final class _Picker implements FilePickPort {
  _Picker(this.picked);

  final Result<({PickedFile file, List<int> bytes})?, AppFailure> picked;

  @override
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>>
  pick() async => picked;
}

void main() {
  GalleryUploads uploadsOn(MediaBucketPort bucket) =>
      GalleryUploads(bucket: bucket, tenantId: 'merchant-1');

  testWidgets('S5 an uploaded gallery image is listed from the bucket', (
    tester,
  ) async {
    final bucket = InMemoryMediaBucket();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GalleryUploadView(
            uploads: uploadsOn(bucket),
            picker: _Picker(
              Ok<({PickedFile file, List<int> bytes})?, AppFailure>((
                file: _hero,
                bytes: <int>[1, 2, 3],
              )),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Merchant gallery'), findsOneWidget);
    expect(find.text('No images yet'), findsOneWidget);

    await tester.tap(find.text('Upload image'));
    await tester.pumpAndSettle();

    expect(find.text('hero.png'), findsOneWidget);
    expect(
      (await bucket.list('gallery', ownerTenantId: 'merchant-1')).valueOrNull,
      <String>['hero.png'],
    );
  });

  testWidgets('S6 a cancelled pick uploads nothing', (tester) async {
    final bucket = InMemoryMediaBucket();

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GalleryUploadView(
            uploads: uploadsOn(bucket),
            picker: _Picker(
              const Ok<({PickedFile file, List<int> bytes})?, AppFailure>(null),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Upload image'));
    await tester.pumpAndSettle();

    expect(find.text('No images yet'), findsOneWidget);
    expect(
      (await bucket.list('gallery', ownerTenantId: 'merchant-1')).valueOrNull,
      isEmpty,
    );
  });

  testWidgets('S7 a bucket failure is shown as its typed message', (
    tester,
  ) async {
    final bucket = InMemoryMediaBucket(
      failWith: () => AppFailure.storage(message: 'bucket offline'),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GalleryUploadView(
            uploads: uploadsOn(bucket),
            picker: _Picker(
              Ok<({PickedFile file, List<int> bytes})?, AppFailure>((
                file: _hero,
                bytes: <int>[1, 2, 3],
              )),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Upload image'));
    await tester.pumpAndSettle();

    expect(find.text('bucket offline'), findsOneWidget);
    expect(find.text('hero.png'), findsNothing);
  });

  testWidgets('S7b a failed listing renders its typed message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GalleryUploadView(
            uploads: uploadsOn(_FailingBucket()),
            picker: _Picker(
              const Ok<({PickedFile file, List<int> bytes})?, AppFailure>(null),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('bucket offline'), findsOneWidget);
    expect(find.text('No images yet'), findsOneWidget);
  });

  testWidgets('S7c a failed pick renders its typed message', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: GalleryUploadView(
            uploads: uploadsOn(InMemoryMediaBucket()),
            picker: _Picker(
              Err<({PickedFile file, List<int> bytes})?, AppFailure>(
                AppFailure.notFound(message: 'no picker'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Upload image'));
    await tester.pumpAndSettle();

    expect(find.text('no picker'), findsOneWidget);
  });
}

/// Answers every bucket call with the same typed failure.
final class _FailingBucket implements MediaBucketPort {
  @override
  Future<Result<MediaAsset, AppFailure>> upload(
    MediaAsset asset,
    List<int> bytes,
  ) async => Err(AppFailure.storage(message: 'bucket offline'));

  @override
  Future<Result<List<int>, AppFailure>> download(MediaAsset asset) async =>
      Err(AppFailure.storage(message: 'bucket offline'));

  @override
  Future<Result<List<String>, AppFailure>> list(
    String bucket, {
    required String ownerTenantId,
    String? prefix,
  }) async => Err(AppFailure.storage(message: 'bucket offline'));
}
