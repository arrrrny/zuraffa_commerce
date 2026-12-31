import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/ui.dart' show CodeField, CodeController;
import 'package:zuraffa_ui/zfa.dart';

import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/studio/studio_adapter.dart';
import 'package:zuraffa_commerce_example/src/application/studio/studio_service.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/storefront_document_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/presentation/storefront/storefront_document.dart';

/// The minimal presentation controller the preview needs: the studio preview
/// is static (no intent is dispatched from it), so dispatch is a typed
/// no-op that never runs for a preview render.
final class _PreviewController
    extends ZfaController<Object, ZorphyIntentBase, Object> {
  _PreviewController() : _state = ZfaSignal<Object>(Object(), Object());

  final ZfaSignal<Object> _state;

  @override
  ZfaSignal<Object> get state => _state;

  @override
  Future<Result<Object?, AppFailure>> dispatch(
    ZorphyIntentBase intent,
    ZfaContext ctx,
  ) async => throw UnimplementedError();

  @override
  void dispose() {}
}

/// The Store Admin workbench (issue #127 / ZC-005): live-edits the
/// `UiScreenDocument` JSON and a promo rule snippet with **instant schema
/// validation** against the fleet document model ([UiScreenDocumentStudioAdapter])
/// and a **live preview** that renders the last-valid document through
/// `UiScreenRenderer` plus the node diff by stable contract id.
///
/// An invalid edit keeps the last valid preview and reports the offending
/// JSON-pointer path — the service contract (FR-009) — so the admin always
/// sees a coherent storefront while they edit.
class StudioView extends StatefulWidget {
  StudioView({
    super.key,
    this.initialDocumentJson,
    this.initialRuleSnippet = '',
    this.promoEngine,
    this.drafts,
    this.draftId = 'studio-draft',
  });

  /// Seed JSON; defaults to a valid storefront document built by the example.
  final String? initialDocumentJson;

  /// The promo rule snippet the preview recomputes against.
  final String initialRuleSnippet;

  /// Optional promo engine; when present the preview total recomputes live.
  final PromoEngine? promoEngine;

  final String draftId;

  /// The preview controller behind the live preview pane (test seam: exposes
  /// its state and dispatch without driving the custom editor).
  late final ZfaController<Object, ZorphyIntentBase, Object> _previewControllerRef;

  ZfaController<Object, ZorphyIntentBase, Object> get previewController =>
      _previewControllerRef;

  /// Optional draft store wired into the studio service (test seam: a failing
  /// store exercises the service's Err path, which the default widget does
  /// not wire).
  final ZfaStoreAdapter<StudioDraft>? drafts;

  /// Test seam: run the document editor's change path with new content, through
  /// the real draft pipeline (validate -> diff -> preview -> banner).
  void updateDocument(String documentJson) => _onDocumentChanged?.call(documentJson);

  /// Test seam: run the promo-rule editor's change path with new content.
  void updateRule(String ruleSnippet) => _onRuleChanged?.call(ruleSnippet);

  late final void Function(String)? _onDocumentChanged;
  late final void Function(String)? _onRuleChanged;

  @override
  State<StudioView> createState() => _StudioViewState();
}

class _StudioViewState extends State<StudioView> {
  late final CodeController _documentController;
  late final CodeController _ruleController;
  late final StudioService _service;
  final _previewController = _PreviewController();
  late final ZfaStore _store;
  final _ctx = ZfaContext.root();

  String? _lastValidJson;
  UiScreenDocument? _lastValidDocument;
  List<String> _changedIds = const <String>[];
  String? _validationPath;
  int? _previewTotalMinor;

  @override
  void initState() {
    super.initState();
    _documentController = CodeController(
      text: widget.initialDocumentJson ?? _defaultDocumentJson(),
    );
    _ruleController = CodeController(text: widget.initialRuleSnippet);
    _store = ZfaStore(
      registry: ZfaTypeRegistry(const <ZorphyEntityDescriptor>[]),
    );
    _service = StudioService(
      port: const UiScreenDocumentStudioAdapter(),
      engine: widget.promoEngine,
      drafts: widget.drafts,
    );
    widget._onDocumentChanged = _onDocumentChanged;
    widget._onRuleChanged = _onRuleChanged;
    widget._previewControllerRef = _previewController;
    _apply(_documentController.text, _ruleController.text);
  }

  @override
  void dispose() {
    _documentController.dispose();
    _ruleController.dispose();
    _previewController.dispose();
    super.dispose();
  }

  void _onDocumentChanged(String text) => _apply(text, _ruleController.text);

  void _onRuleChanged(String text) => _apply(_documentController.text, text);

  void _apply(String documentJson, String ruleSnippet) {
    _service
        .edit(
          draftId: widget.draftId,
          documentJson: documentJson,
          ruleSnippet: ruleSnippet,
          context: _ctx,
        )
        .then((result) async {
          if (!mounted) return;
          switch (result) {
            case Ok(:final value):
              final lastValid = value.lastValidTreeJson; // new valid, else previous valid (null on first invalid)
              setState(() {
                if (value.valid && lastValid != null) {
                  _changedIds = _lastValidJson == null
                      ? const <String>[]
                      : (_service
                                .diff(_lastValidJson!, lastValid, _ctx)
                                .valueOrNull ??
                            const <String>[]);
                  _lastValidJson = lastValid;
                  _validationPath = null;
                } else {
                  // Invalid: keep the last valid preview, report the path, and
                  // still show the banner (an invalid-first edit has no previous
                  // tree, so the preview reads "No valid preview yet").
                  _changedIds = const <String>[];
                  _validationPath = value.validationPath;
                  if (lastValid != null) _lastValidJson = lastValid;
                }
                _lastValidDocument = _parseValid(lastValid ?? '');
                _previewTotalMinor = _service
                    .lastPreviewTotalMinor(_ctx)
                    .valueOrNull;
              });
            case Err(:final failure):
              setState(() => _validationPath = failure.message);
          }
        });
  }

  UiScreenDocument? _parseValid(String canonicalJson) {
    try {
      final raw = jsonDecode(canonicalJson);
      if (raw is! Map<String, Object?>) return null;
      final parsed = const UiScreenBoundaryParser().parse(raw);
      return parsed.fold<UiScreenDocument?>(
        (document) => document,
        (_) => null,
      );
    } catch (_) {
      return null;
    }
  }

  String _defaultDocumentJson() => jsonEncode(
    buildStorefrontDocument(
      screenId: 'home',
      title: 'Storefront',
      slots: <StorefrontSlot>[
        const StorefrontSlot(
          'hero',
          params: <String, Object?>{'title': 'Summer sale'},
        ),
        const StorefrontSlot('flash-collection'),
        const StorefrontSlot(
          'promo-grid',
          params: <String, Object?>{'itemCount': 3},
        ),
      ],
    ).valueOrNull!.toWire(),
  );

  @override
  Widget build(BuildContext context) {
    final document = _lastValidDocument;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Store Admin — Live SDUI & Promo Studio'),
      ),
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  _validationBanner(),
                  const Text(
                    'Screen document (UiScreenDocument JSON)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 340,
                    child: CodeField(
                      key: const Key('documentEditor'),
                      controller: _documentController,
                      minLines: 12,
                      maxLines: 24,
                      onChanged: _onDocumentChanged,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Promo rule snippet',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    height: 160,
                    child: CodeField(
                      key: const Key('ruleEditor'),
                      controller: _ruleController,
                      minLines: 3,
                      maxLines: 8,
                      onChanged: _onRuleChanged,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _diffPanel(),
                ],
              ),
            ),
          ),
          const VerticalDivider(width: 1),
          Expanded(flex: 4, child: _previewPane(document)),
        ],
      ),
    );
  }

  Widget _validationBanner() {
    final path = _validationPath;
    final color = path == null ? Colors.green : Colors.red;
    final total = _previewTotalMinor;
    final label = path == null
        ? (total == null
              ? 'Valid — preview live'
              : 'Valid — preview live · promo total: $total minor')
        : 'Invalid — $path\nPreview keeps the last valid document';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        border: Border.all(color: color),
      ),
      child: Text(label, style: TextStyle(color: color)),
    );
  }

  Widget _diffPanel() {
    if (_changedIds.isEmpty) {
      return const Text(
        'No pending node changes.',
        style: TextStyle(fontSize: 12),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const Text(
          'Changed nodes (by contractId):',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
        ),
        const SizedBox(height: 4),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: _changedIds
              .map(
                (id) =>
                    Chip(label: Text(id, style: const TextStyle(fontSize: 11))),
              )
              .toList(),
        ),
      ],
    );
  }

  Widget _previewPane(UiScreenDocument? document) {
    if (document == null) {
      return const Center(child: Text('No valid preview yet.'));
    }
    return SingleChildScrollView(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          const Text(
            'Live preview',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          UiScreenRenderer.fromDocument(
            document,
            controller: _previewController,
            store: _store,
            registry: storefrontRegistry(),
          ),
        ],
      ),
    );
  }
}
