import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/plugins.dart' show PickedFile;

import '../../application/media/return_photo_service.dart';
import '../../application/scanning/scan_service.dart';
import '../../domain/domain.dart';
import '../../infrastructure/vendure/fake_catalog.dart';
import '../media/demo_gallery_picker.dart';
import '../tools/scripted_adapters.dart';

/// The barcode/OCR scanner: picks an image, runs it through [ScanService]
/// (real parsing, fixture OCR engine) and shows the parsed total, gift code or
/// SKU plus the resolved catalog title.
class ScannerView extends StatefulWidget {
  const ScannerView({super.key, this.picker, this.engine, this.catalog});

  /// The image source; defaults to the in-app demo gallery picker.
  final FilePickPort? picker;

  /// The OCR seam; defaults to the deterministic fixture engine.
  final OcrEnginePort? engine;

  /// SKU to product-title lookup for barcode scans; defaults to the fake catalog.
  final String? Function(String)? catalog;

  @override
  State<ScannerView> createState() => _ScannerViewState();
}

class _ScannerViewState extends State<ScannerView> {
  late final ScanService _service = ScanService(
    engine: widget.engine ?? const FixtureOcrEngine(),
    catalogBySku: widget.catalog ?? (sku) => _katalog[sku],
  );

  static final Map<String, String> _katalog = <String, String>{
    for (final product in FakeCatalog.products()) product.sku: product.title,
  };

  String _kind = 'receipt';
  PickedFile? _picked;
  ScanResult? _scan;
  String? _resolvedTitle;
  String? _error;

  Future<void> _scanImage() async {
    final picked = await (widget.picker ?? const DemoGalleryPicker()).pick();
    if (!mounted) return;
    switch (picked) {
      case Err(:final failure):
        setState(() => _error = failure.message);
      case Ok(:final value):
        if (value == null) {
          setState(() => _error = 'no image selected');
          return;
        }
        final file = value.file;
        final bytes = value.bytes;
        setState(() {
          _picked = file;
          _scan = null;
          _resolvedTitle = null;
          _error = null;
        });
        final result = await _service.scan(_kind, bytes, ZfaContext.root());
        if (!mounted) return;
        switch (result) {
          case Err(:final failure):
            setState(() => _error = failure.message);
          case Ok(:final value):
            setState(() {
              _scan = value.scan;
              _resolvedTitle = value.resolvedProductTitle;
            });
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final scan = _scan;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text('Scan', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          children: <Widget>[
            for (final kind in const <String>['receipt', 'giftCard', 'barcode'])
              ChoiceChip(
                label: Text(kind),
                selected: _kind == kind,
                onSelected: (_) => setState(() => _kind = kind),
              ),
          ],
        ),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: _scanImage,
          icon: const Icon(Icons.search),
          label: const Text('Scan image'),
        ),
        if (_picked != null) ...<Widget>[
          const SizedBox(height: 12),
          Text('Picked: ${_picked!.name}'),
        ],
        if (_error != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: Colors.red)),
        ],
        if (scan != null) ...<Widget>[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Kind: ${scan.kind}'),
                  Text('Confidence: ${scan.confidence}'),
                  if (scan.parsedTotalMinor != null)
                    Text('Total: ${scan.parsedTotalMinor} minor'),
                  if (scan.parsedGiftCode != null)
                    Text('Gift code: ${scan.parsedGiftCode}'),
                  if (scan.parsedSku != null) Text('SKU: ${scan.parsedSku}'),
                  if (_resolvedTitle != null) Text('Product: $_resolvedTitle'),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
