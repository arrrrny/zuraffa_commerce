import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/plugins.dart';
import 'package:zuraffa_commerce_example/src/application/media/gallery_service.dart';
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
  GalleryService serviceOn(MediaBucketPort bucket, FilePickPort picker) =>
      GalleryService(bucket: bucket, picker: picker, tenantId: 'merchant-1');

  Widget host(GalleryService service) => MaterialApp(
    home: Scaffold(body: GalleryUploadView(service: service)),
  );

  testWidgets('S5 an uploaded gallery image is listed from the bucket', (
    tester,
  ) async {
    final bucket = InMemoryMediaBucket();

    await tester.pumpWidget(
      host(
        serviceOn(
          bucket,
          _Picker(
            Ok<({PickedFile file, List<int> bytes})?, AppFailure>((
              file: _hero,
              bytes: <int>[1, 2, 3],
            )),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Merchant gallery'), findsOneWidget);
    expect(find.text('Nothing uploaded yet'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();

    expect(find.text('Uploaded hero.png'), findsOneWidget);
    expect(find.text('hero.png'), findsOneWidget);
    expect(
      (await bucket.list('gallery', ownerTenantId: 'merchant-1')).valueOrNull,
      <String>['hero.png'],
    );
  });

  testWidgets('S6 a cancelled pick uploads nothing', (tester) async {
    final bucket = InMemoryMediaBucket();

    await tester.pumpWidget(
      host(
        serviceOn(
          bucket,
          _Picker(
            const Ok<({PickedFile file, List<int> bytes})?, AppFailure>(null),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();

    expect(find.text('Pick cancelled'), findsOneWidget);
    expect(
      (await bucket.list('gallery', ownerTenantId: 'merchant-1')).valueOrNull,
      isEmpty,
    );
  });

  testWidgets('S7 a bucket failure is shown as its typed message', (
    tester,
  ) async {
    await tester.pumpWidget(
      host(
        serviceOn(
          InMemoryMediaBucket(
            failWith: () => AppFailure.storage(message: 'bucket offline'),
          ),
          _Picker(
            Ok<({PickedFile file, List<int> bytes})?, AppFailure>((
              file: _hero,
              bytes: <int>[1, 2, 3],
            )),
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();

    expect(find.text('bucket offline'), findsOneWidget);
    expect(find.text('hero.png'), findsNothing);
  });

  test(
    'S7b a failed listing surfaces its typed message from the service',
    () async {
      final service = serviceOn(
        _FailingBucket(),
        _Picker(
          const Ok<({PickedFile file, List<int> bytes})?, AppFailure>(null),
        ),
      );

      final listed = await service.list(ZfaContext.root());

      expect(listed.errorOrNull?.message, 'bucket offline');
    },
  );

  testWidgets('S7c a failed pick renders its typed message', (tester) async {
    await tester.pumpWidget(
      host(
        serviceOn(
          InMemoryMediaBucket(),
          _Picker(
            Err<({PickedFile file, List<int> bytes})?, AppFailure>(
              AppFailure.notFound(message: 'no picker'),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();

    expect(find.text('no picker'), findsOneWidget);
  });

  testWidgets('S7d a failed listing renders its typed message', (tester) async {
    await tester.pumpWidget(
      host(
        serviceOn(
          _FailingBucket(),
          _Picker(
            const Ok<({PickedFile file, List<int> bytes})?, AppFailure>(null),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('bucket offline'), findsOneWidget);
    expect(find.text('Nothing uploaded yet'), findsNothing);
  });

  testWidgets('S7e a double tap starts a single upload', (tester) async {
    final picker = _GatedPicker(
      Ok<({PickedFile file, List<int> bytes})?, AppFailure>((
        file: _hero,
        bytes: <int>[1, 2, 3],
      )),
    );
    await tester.pumpWidget(host(serviceOn(InMemoryMediaBucket(), picker)));
    await tester.pumpAndSettle();

    // Both taps land while the first pick is still held open.
    await tester.tap(find.byIcon(Icons.upload));
    await tester.tap(find.byIcon(Icons.upload));
    expect(picker.calls, 1);

    picker.release();
    await tester.pumpAndSettle();

    expect(picker.calls, 1);
    expect(find.text('Uploaded hero.png'), findsOneWidget);
  });
}

/// Holds the pick open until the test releases it.
final class _GatedPicker implements FilePickPort {
  _GatedPicker(this.picked);

  final Result<({PickedFile file, List<int> bytes})?, AppFailure> picked;
  final Completer<void> _gate = Completer<void>();
  int calls = 0;

  void release() => _gate.complete();

  @override
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>>
  pick() async {
    calls++;
    await _gate.future;
    return picked;
  }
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
