import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/plugins.dart';
import 'package:zuraffa_commerce_example/src/application/media/return_photo_service.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';

final class _ScriptedPicker implements FilePickPort {
  _ScriptedPicker(this.result);

  final Result<({PickedFile file, List<int> bytes})?, AppFailure>? result;

  @override
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>> pick() {
    final value = result;
    if (value == null) {
      return Future.value(
        const Ok<({PickedFile file, List<int> bytes})?, AppFailure>(null),
      );
    }
    return Future.value(value);
  }
}

void main() {
  final ctx = ZfaContext.root();
  PickedFile photo() => PickedFile.fromTrusted(
    path: '/tmp/claim.png',
    name: 'claim.png',
    size: 3,
    mimeType: 'image/png',
  );

  ReturnPhotoService serviceOn({
    InMemoryMediaBucket? bucket,
    Result<({PickedFile file, List<int> bytes})?, AppFailure>? pick,
  }) => ReturnPhotoService(
    bucket: bucket ?? InMemoryMediaBucket(),
    picker: _ScriptedPicker(pick),
    tenantId: 'shopper',
  );

  group('return photo', () {
    test('U51 a picked photo is stored and linked to the claim', () async {
      final bucket = InMemoryMediaBucket();
      final service = serviceOn(
        bucket: bucket,
        pick: Ok((file: photo(), bytes: [1, 2, 3])),
      );

      final attached = await service.attach(
        orderId: 'o-1',
        claimId: 'c-1',
        context: ctx,
      );

      final stored = attached.valueOrNull;
      expect(stored?.photo?.objectKey, startsWith('o-1/c-1/'));
      final readBack = await bucket.download(stored!.photo!);
      expect(readBack.valueOrNull, [1, 2, 3]);
    });

    test('U52 a canceled pick is a no-op on the claim', () async {
      final service = serviceOn();

      final attached = await service.attach(
        orderId: 'o-1',
        claimId: 'c-1',
        context: ctx,
      );

      expect(attached.valueOrNull?.photo, isNull);
      expect(attached.errorOrNull, isNull);
    });

    test('U53 a storage failure keeps the claim unchanged and surfaces a '
        'typed failure', () async {
      final bucket = InMemoryMediaBucket(
        failWith: () => AppFailure.storage(message: 'bucket down'),
      );
      final service = serviceOn(
        bucket: bucket,
        pick: Ok((file: photo(), bytes: [1, 2, 3])),
      );

      final attached = await service.attach(
        orderId: 'o-1',
        claimId: 'c-1',
        context: ctx,
      );

      expect(attached.errorOrNull, isA<AppFailure>());
      expect(
        (await bucket.list('claims', ownerTenantId: 'shopper')).valueOrNull,
        isEmpty,
      );
    });

    test('U44 a picker failure is a typed failure', () async {
      final service = serviceOn(
        pick: Err(AppFailure.storage(message: 'picker broke')),
      );

      final attached = await service.attach(
        orderId: 'o-1',
        claimId: 'c-1',
        context: ctx,
      );

      expect(attached.errorOrNull, isA<AppFailure>());
    });
  });
}
