import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/plugins.dart' show PickedFile;

import '../../application/media/return_photo_service.dart';

/// Demo file picker: answers one small in-memory PNG until the
/// zuraffa_file_picker platform channel is wired.
class DemoGalleryPicker implements FilePickPort {
  const DemoGalleryPicker();

  @override
  Future<Result<({PickedFile file, List<int> bytes})?, AppFailure>>
  pick() async => Ok((
    file: PickedFile.fromTrusted(
      path: 'memory/gallery.png',
      name: 'gallery.png',
      size: 4,
      mimeType: 'image/png',
    ),
    bytes: const <int>[1, 2, 3, 4],
  ));
}
