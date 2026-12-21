import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/plugins.dart';
import 'package:zuraffa_commerce_example/src/application/failures.dart';
import 'package:zuraffa_commerce_example/src/application/media/gallery_service.dart';
import 'package:zuraffa_commerce_example/src/application/media/return_photo_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';
import 'package:zuraffa_commerce_example/src/presentation/dashboard/gallery_upload_view.dart';

final class _ScriptedPicker implements FilePickPort {
  _ScriptedPicker(this.result);

  final Result<({PickedFile file, List<int> bytes})?, AppFailure> result;

  @override
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>> pick() =>
      Future.value(result);
}

void main() {
  Widget host(MediaBucketPort bucket, FilePickPort picker) => MaterialApp(
    home: Scaffold(
      body: GalleryUploadView(
        service: GalleryService(
          bucket: bucket,
          picker: picker,
          tenantId: 'admin',
        ),
        context: ZfaContext.root(),
      ),
    ),
  );

  PickedFile image() => PickedFile.fromTrusted(
    path: 'image.png',
    name: 'image.png',
    size: 3,
    mimeType: 'image/png',
  );

  MediaAsset asset() => MediaAsset.fromTrusted(
    bucket: 'gallery',
    objectKey: 'image.png',
    contentType: 'image/png',
    checksum: '',
    ownerTenantId: 'admin',
    kind: 'galleryImage',
  );

  testWidgets('a picked image uploads and lists under the merchant tenant', (
    tester,
  ) async {
    final bucket = InMemoryMediaBucket();
    await tester.pumpWidget(
      host(bucket, _ScriptedPicker(Ok((file: image(), bytes: <int>[1, 2, 3])))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();

    expect(find.text('Uploaded image.png'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('gallery-image.png')),
      findsOneWidget,
    );
    final readBack = await bucket.download(asset());
    expect(readBack.valueOrNull, <int>[1, 2, 3]);
  });

  testWidgets('a cancelled pick changes nothing', (tester) async {
    final bucket = InMemoryMediaBucket();
    await tester.pumpWidget(
      host(
        bucket,
        _ScriptedPicker(
          const Ok<({PickedFile file, List<int> bytes})?, AppFailure>(null),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();

    expect(find.text('Pick cancelled'), findsOneWidget);
    final listed = await bucket.list('gallery', ownerTenantId: 'admin');
    expect(listed.valueOrNull, isEmpty);
  });

  testWidgets('a storage failure surfaces as a typed message', (tester) async {
    final bucket = InMemoryMediaBucket(
      failWith: () => storageFailed('upload', 'bucket unreachable'),
    );
    await tester.pumpWidget(
      host(bucket, _ScriptedPicker(Ok((file: image(), bytes: <int>[1, 2, 3])))),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();

    expect(
      find.text('storage upload failed: bucket unreachable'),
      findsOneWidget,
    );
  });

  testWidgets('a picker failure surfaces as a typed message', (tester) async {
    await tester.pumpWidget(
      host(
        InMemoryMediaBucket(),
        _ScriptedPicker(Err(storageFailed('pick', 'picker unavailable'))),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();

    expect(
      find.text('storage pick failed: picker unavailable'),
      findsOneWidget,
    );
  });
}
