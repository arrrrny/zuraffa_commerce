import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/importers/supplier_import_service.dart';
import '../../domain/domain.dart';
import '../../infrastructure/files/catalog_csv_importer.dart';
import '../tools/scripted_adapters.dart';

/// Supplier document import: HTML through the sanitizing Markdown converter
/// (compute pool) and CSV through the catalog importer, each reporting its
/// typed outcome.
class SupplierImportView extends StatefulWidget {
  const SupplierImportView({
    super.key,
    this.htmlService,
    this.csvImporter,
    this.htmlImportOverride,
    this.csvImportOverride,
  });

  /// Injected HTML service; a failing one pins the HTML error arm.
  final SupplierImportService? htmlService;

  /// Injected CSV importer; a failing one pins the CSV error arm.
  final CatalogCsvImporter? csvImporter;

  /// Overrides the HTML import; an error pins the HTML error arm.
  final Result<SupplierDocument, AppFailure> Function(
    String documentId,
    String html,
    ZfaContext context,
  )?
  htmlImportOverride;

  /// Overrides the CSV import; an error pins the CSV error arm.
  final Result<
    ({
      int imported,
      List<({int row, String reason})> errors,
      List<String> conflicts,
    }),
    AppFailure
  >
  Function(String csv)?
  csvImportOverride;

  @override
  State<SupplierImportView> createState() => _SupplierImportViewState();
}

class _SupplierImportViewState extends State<SupplierImportView> {
  late final SupplierImportService _htmlService =
      widget.htmlService ??
      SupplierImportService(
        converter: const ScriptedMarkdownConversionPort(),
        pool: const ScriptedComputePool(),
      );

  late final CatalogCsvImporter _csvImporter =
      widget.csvImporter ??
      CatalogCsvImporter(
        products: InMemoryZfaStore<StoreProduct>(
          store: ZfaStore(registry: ZfaTypeRegistry([StoreProduct.descriptor])),
          descriptor: StoreProduct.descriptor,
        ),
      );

  String _mode = 'html';
  final TextEditingController _input = TextEditingController();
  String? _result;
  String? _error;

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  Future<void> _import() async {
    final documentId = 'doc-${DateTime.now().microsecondsSinceEpoch}';
    switch (_mode) {
      case 'html':
        final result = widget.htmlImportOverride != null
            ? widget.htmlImportOverride!(
                documentId,
                _input.text,
                ZfaContext.root(),
              )
            : await _htmlService.import(
                documentId: documentId,
                html: _input.text,
                context: ZfaContext.root(),
              );
        if (!mounted) return;
        switch (result) {
          case Err(:final failure):
            setState(() => _error = failure.message);
          case Ok(:final value):
            setState(() {
              _error = null;
              _result =
                  'Markdown: ${value.markdown}\nOutcome: ${value.outcome}';
            });
        }
      case _:
        final result = widget.csvImportOverride != null
            ? widget.csvImportOverride!(_input.text)
            : await _csvImporter.import(_input.text);
        if (!mounted) return;
        switch (result) {
          case Err(:final failure):
            setState(() => _error = failure.message);
          case Ok(:final value):
            setState(() {
              _error = null;
              final errors = value.errors.map(
                (e) => 'row ${e.row}: ${e.reason}',
              );
              _result =
                  'Imported: ${value.imported}\n'
                  'Conflicts: ${value.conflicts.join(', ')}\n'
                  'Errors: ${errors.isEmpty ? 'none' : errors.join('; ')}';
            });
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text(
          'Supplier import',
          style: Theme.of(context).textTheme.headlineSmall,
        ),
        const SizedBox(height: 12),
        SegmentedButton<String>(
          segments: const <ButtonSegment<String>>[
            ButtonSegment<String>(value: 'html', label: Text('HTML')),
            ButtonSegment<String>(value: 'csv', label: Text('CSV')),
          ],
          selected: <String>{_mode},
          onSelectionChanged: (selection) =>
              setState(() => _mode = selection.first),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _input,
          maxLines: 8,
          decoration: InputDecoration(
            labelText: _mode == 'html' ? 'Supplier HTML' : 'Catalog CSV',
            hintText: _mode == 'html'
                ? '<table><tr><td>Size</td><td>42</td></tr></table>'
                : 'sku,title,brand,category,handle\nSKU-001,Beans,Acme,Coffee,beans',
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _import, child: const Text('Import')),
        if (_error != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: Colors.red)),
        ],
        if (_result != null) ...<Widget>[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Text(_result!),
            ),
          ),
        ],
      ],
    );
  }
}
