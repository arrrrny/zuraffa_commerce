import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../../application/pricing/promo_engine.dart';
import '../../application/studio/studio_service.dart';
import '../../domain/domain.dart';
import '../tools/scripted_adapters.dart';

/// The design-studio sandbox: edits an SDUI document, validates it through the
/// [StudioPort] seam, previews the total with the promo engine, and diffs the
/// changed node ids against the previous valid tree.
class StudioView extends StatefulWidget {
  const StudioView({
    super.key,
    this.service,
    this.diffOverride,
    this.editOverride,
  });

  /// Injected service (defaults to the scripted one); a failing store makes
  /// [StudioService.edit] return an error.
  final StudioService? service;

  /// Overrides the diff; returning an error pins the diff-error arm.
  final Result<List<String>, AppFailure> Function(String before, String after)?
  diffOverride;

  /// Overrides the edit; returning an error pins the edit-error arm.
  final Result<StudioDraft, AppFailure> Function(
    String draftId,
    String documentJson,
    String ruleSnippet,
    ZfaContext context,
  )?
  editOverride;

  @override
  State<StudioView> createState() => _StudioViewState();
}

class _StudioViewState extends State<StudioView> {
  static const String _draftId = 'studio-draft-1';

  late final StudioService _service =
      widget.service ??
      StudioService(
        port: const ScriptedStudioPort(),
        drafts: _drafts(),
        engine: PromoEngine(sandbox: const ScriptedRuleSandboxPort()),
      );

  ZfaStoreAdapter<StudioDraft> _drafts() => InMemoryZfaStore<StudioDraft>(
    store: ZfaStore(registry: ZfaTypeRegistry([StudioDraft.descriptor])),
    descriptor: StudioDraft.descriptor,
  );

  final TextEditingController _document = TextEditingController(
    text: '{"root":{"id":"root","type":"column","children":[]}}',
  );
  final TextEditingController _rule = TextEditingController(text: 'tier:10');
  StudioDraft? _draft;
  List<String> _changed = <String>[];
  int? _previewTotalMinor;
  String? _error;

  @override
  void dispose() {
    _document.dispose();
    _rule.dispose();
    super.dispose();
  }

  Future<void> _edit() async {
    final previous = _draft?.lastValidTreeJson;
    final result = widget.editOverride != null
        ? widget.editOverride!(
            _draftId,
            _document.text,
            _rule.text,
            ZfaContext.root(),
          )
        : await _service.edit(
            draftId: _draftId,
            documentJson: _document.text,
            ruleSnippet: _rule.text,
            context: ZfaContext.root(),
          );
    if (!mounted) return;
    switch (result) {
      case Err(:final failure):
        setState(() {
          _error = failure.message;
          _changed = <String>[];
        });
      case Ok(:final value):
        if (!value.valid) {
          setState(() {
            _draft = value;
            _error = value.validationPath ?? 'invalid document';
            _changed = <String>[];
            _previewTotalMinor = null;
          });
          return;
        }
        final diff = (widget.diffOverride ?? _service.diff)(
          previous ?? value.lastValidTreeJson ?? '',
          value.lastValidTreeJson ?? '',
        );
        setState(() {
          _draft = value;
          _error = null;
          _changed = switch (diff) {
            Ok(:final value) => value,
            Err(:final failure) => <String>[failure.message],
          };
          _previewTotalMinor = _service.lastPreviewTotalMinor().valueOrNull;
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    final draft = _draft;
    return ListView(
      padding: const EdgeInsets.all(16),
      children: <Widget>[
        Text('Studio', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        TextField(
          controller: _document,
          maxLines: 6,
          decoration: const InputDecoration(labelText: 'Document JSON'),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _rule,
          decoration: const InputDecoration(labelText: 'Rule snippet'),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: _edit, child: const Text('Edit & save')),
        if (_error != null) ...<Widget>[
          const SizedBox(height: 12),
          Text(_error!, style: const TextStyle(color: Colors.red)),
        ],
        if (draft != null) ...<Widget>[
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Valid: ${draft.valid}'),
                  if (draft.validationPath != null)
                    Text('Path: ${draft.validationPath}'),
                  if (_previewTotalMinor != null)
                    Text('Preview total: $_previewTotalMinor minor'),
                  if (_changed.isNotEmpty)
                    Text('Changed nodes: ${_changed.join(', ')}'),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
