import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/media/return_photo_service.dart';
import '../../domain/domain.dart';
import '../../infrastructure/media/media_bucket.dart';

/// Merchant gallery upload surface.
///
/// Picks one file through [FilePickPort], uploads it to the merchant's
/// namespace of [MediaBucketPort] and lists what the bucket holds. A cancelled
/// pick uploads nothing; a typed failure is shown verbatim and leaves the list
/// unchanged.
class GalleryUploadView extends StatefulWidget {
  const GalleryUploadView({
    super.key,
    required this.bucket,
    required this.picker,
    required this.tenantId,
  });

  final MediaBucketPort bucket;
  final FilePickPort picker;
  final String tenantId;

  @override
  State<GalleryUploadView> createState() => _GalleryUploadViewState();
}

class _GalleryUploadViewState extends State<GalleryUploadView> {
  List<String> _objects = const <String>[];
  String? _error;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _refresh();
  }

  Future<void> _refresh() async {
    final listed = await widget.bucket.list(
      'gallery',
      ownerTenantId: widget.tenantId,
    );
    if (!mounted) return;
    switch (listed) {
      case Ok(:final value):
        setState(() {
          _objects = value;
          _error = null;
        });
      case Err(:final failure):
        setState(() => _error = failure.message);
    }
  }

  Future<void> _upload() async {
    setState(() => _busy = true);
    final picked = await widget.picker.pick();
    if (!mounted) return;
    switch (picked) {
      case Err(:final failure):
        setState(() {
          _busy = false;
          _error = failure.message;
        });
      case Ok(:final value):
        if (value == null) {
          setState(() => _busy = false);
          return;
        }
        final asset = MediaAsset.fromTrusted(
          bucket: 'gallery',
          objectKey: value.file.name,
          contentType: value.file.mimeType ?? 'application/octet-stream',
          checksum: '',
          ownerTenantId: widget.tenantId,
          kind: 'galleryImage',
        );
        final uploaded = await widget.bucket.upload(asset, value.bytes);
        if (!mounted) return;
        switch (uploaded) {
          case Err(:final failure):
            setState(() {
              _busy = false;
              _error = failure.message;
            });
          case Ok():
            setState(() {
              _busy = false;
              _error = null;
            });
            await _refresh();
        }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      ListTile(
        title: const Text('Merchant gallery'),
        subtitle: const Text('Uploads land under the merchant namespace'),
        trailing: FilledButton.icon(
          onPressed: _busy ? null : _upload,
          icon: const Icon(Icons.upload_file),
          label: const Text('Upload image'),
        ),
      ),
      if (_error case final error?)
        ListTile(leading: const Icon(Icons.error_outline), title: Text(error)),
      Expanded(
        child: _objects.isEmpty
            ? const Center(child: Text('No images yet'))
            : ListView(
                children: <Widget>[
                  for (final key in _objects)
                    ListTile(
                      dense: true,
                      leading: const Icon(Icons.image),
                      title: Text(key),
                    ),
                ],
              ),
      ),
    ],
  );
}
