import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/plugins.dart';
import 'package:zuraffa_commerce_example/src/application/media/gallery_service.dart';
import 'package:zuraffa_commerce_example/src/application/media/return_photo_service.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/media/media_bucket.dart';

final class _ScriptedPicker implements FilePickPort {
  _ScriptedPicker(this.result);

  final Result<({PickedFile file, List<int> bytes})?, AppFailure> result;

  @override
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>> pick() =>
      Future.value(result);
}

void main() {
  test(
    'a picked file without a mime type stores the octet-stream default',
    () async {
      final service = GalleryService(
        bucket: InMemoryMediaBucket(),
        picker: _ScriptedPicker(
          Ok((
            file: PickedFile.fromTrusted(
              path: 'blob.bin',
              name: 'blob.bin',
              size: 2,
            ),
            bytes: <int>[7, 8],
          )),
        ),
        tenantId: 'admin',
      );

      final uploaded = await service.upload(ZfaContext.root());

      expect(uploaded.valueOrNull?.contentType, 'application/octet-stream');
    },
  );
}
