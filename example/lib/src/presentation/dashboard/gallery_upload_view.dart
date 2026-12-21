import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/media/gallery_service.dart';

/// The merchant gallery uploader: uploads one picked image through
/// [GalleryService] and lists what is stored under the merchant's tenant.
class GalleryUploadView extends StatefulWidget {
  const GalleryUploadView({super.key, required this.service});

  final GalleryService service;

  @override
  State<GalleryUploadView> createState() => _GalleryUploadViewState();
}

class _GalleryUploadViewState extends State<GalleryUploadView> {
  List<String> _keys = const <String>[];
  String _status = 'Nothing uploaded yet';
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<void> _reload() async {
    final listed = await widget.service.list(ZfaContext.root());
    if (!mounted) return;
    switch (listed) {
      case Ok(:final value):
        setState(() => _keys = value);
      case Err(:final failure):
        // Keep the previous keys: a failed listing is not an empty gallery.
        setState(() => _status = failure.message);
    }
  }

  Future<void> _upload() async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final uploaded = await widget.service.upload(ZfaContext.root());
      if (!mounted) return;
      switch (uploaded) {
        case Err(:final failure):
          setState(() => _status = failure.message);
        case Ok(:final value):
          if (value == null) {
            setState(() => _status = 'Pick cancelled');
            return;
          }
          setState(() => _status = 'Uploaded ${value.objectKey}');
          await _reload();
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      ListTile(
        dense: true,
        leading: const Icon(Icons.add_photo_alternate),
        title: const Text('Merchant gallery'),
        subtitle: Text(_status),
        trailing: IconButton(
          icon: const Icon(Icons.upload),
          tooltip: 'Upload gallery image',
          onPressed: _busy ? null : _upload,
        ),
      ),
      for (final key in _keys)
        ListTile(
          key: ValueKey<String>('gallery-$key'),
          dense: true,
          leading: const Icon(Icons.image),
          title: Text(key),
        ),
    ],
  );
}
