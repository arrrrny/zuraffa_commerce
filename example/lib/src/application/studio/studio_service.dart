import 'dart:convert';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

/// The SDUI document validation seam (the fleet document model is the live
/// implementation; a scripted port stands in until it lands - misfire M14).
abstract interface class StudioPort {
  /// Returns the canonical tree JSON for a valid document, or a typed failure
  /// carrying the offending path.
  Future<Result<String, AppFailure>> validate(String documentJson);
}

/// Edits a studio draft: validates the document, keeps the last valid tree,
/// and diffs previews by stable node id.
final class StudioService {
  StudioService({
    required this.port,
    this.engine,
    this.drafts,
    this.previewSubtotalMinor = 10000,
    this.telemetry,
  });

  final StudioPort port;
  final PromoEngine? engine;
  final ZfaStoreAdapter<StudioDraft>? drafts;
  final int previewSubtotalMinor;
  final Telemetry? telemetry;

  StudioDraft? _draft;
  int? _previewTotalMinor;

  /// The total the promo engine last computed for the preview, if any.
  ///
  /// [context] is optional until this in-memory read observes cancellation or
  /// telemetry; a caller may still pass its context.
  Result<int?, AppFailure> lastPreviewTotalMinor([ZfaContext? context]) =>
      Ok(_previewTotalMinor);

  /// Reads a persisted draft back.
  Future<Result<StudioDraft, AppFailure>> load(
    String draftId,
    ZfaContext context,
  ) => tracedResult(telemetry, 'studio.load', () async {
    final store = drafts;
    if (store == null) {
      return Err(AppFailure.unexpected(message: 'no draft store wired'));
    }
    final read = await store.read(draftId);
    switch (read) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        if (value == null) {
          return Err(AppFailure.notFound(message: 'no draft $draftId'));
        }
        return Ok(value);
    }
  }, attributes: <String, String>{'studio.draft_id': draftId});

  /// Validates and stores [documentJson] as the draft's tree when it is valid;
  /// an invalid edit keeps the previous valid tree and records the path.
  Future<Result<StudioDraft, AppFailure>> edit({
    required String draftId,
    required String documentJson,
    required String ruleSnippet,
    required ZfaContext context,
  }) => tracedResult(telemetry, 'studio.edit', () async {
    final validated = await port.validate(documentJson);
    switch (validated) {
      case Err(:final failure):
        final draft = StudioDraft.fromTrusted(
          draftId: draftId,
          documentJson: documentJson,
          ruleSnippet: ruleSnippet,
          valid: false,
          validationPath: failure.message,
          lastValidTreeJson: _draft?.lastValidTreeJson,
        );
        _draft = draft;
        return Ok(draft);
      case Ok(:final value):
        final draft = StudioDraft.fromTrusted(
          draftId: draftId,
          documentJson: documentJson,
          ruleSnippet: ruleSnippet,
          valid: true,
          lastValidTreeJson: value,
        );
        _draft = draft;
        if (engine case final promo?) {
          final total = await promo.evaluate(
            source: ruleSnippet,
            regionCode: 'US',
            subtotalMinor: previewSubtotalMinor,
          );
          _previewTotalMinor = total.valueOrNull?.totalMinor;
        }
        if (drafts case final store?) {
          final persisted = await store.upsert(draft);
          switch (persisted) {
            case Err(:final failure):
              return Err(failure);
            case Ok():
          }
        }
        return Ok(draft);
    }
  }, attributes: <String, String>{'studio.draft_id': draftId});

  /// The stable ids of nodes that changed between two tree JSON documents.
  ///
  /// A node's own scalar fields are compared (not its subtree), so editing a
  /// child implicates the child, never its ancestors.
  ///
  /// [context] is optional until this in-memory diff observes cancellation or
  /// telemetry; a caller may still pass its context.
  Result<List<String>, AppFailure> diff(
    String beforeJson,
    String afterJson, [
    ZfaContext? context,
  ]) => Ok(
    tracedValue(telemetry, 'studio.diff', () {
      final before = _ownFields(beforeJson);
      final after = _ownFields(afterJson);
      final changed = <String>{
        for (final id in {...before.keys, ...after.keys})
          if (before[id] != after[id]) id,
      };
      return changed.toList()..sort();
    }),
  );

  Map<String, String> _ownFields(String json) {
    final out = <String, String>{};
    void walk(Object? node) {
      if (node is Map<String, Object?>) {
        // The fleet wire keys the stable id `contractId`; the scripted stand-in
        // and older fixtures use `id`. Prefer `contractId`, fall back to `id`,
        // so a one-node edit implicates that node on either wire format.
        final id = node['contractId'] is String
            ? node['contractId']
            : node['id'];
        if (id is String) {
          out[id] = jsonEncode(<String, Object?>{
            for (final entry in node.entries)
              if (entry.value is! Map && entry.value is! List)
                entry.key: entry.value,
          });
        }
        for (final value in node.values) {
          walk(value);
        }
      } else if (node is List<Object?>) {
        for (final value in node) {
          walk(value);
        }
      }
    }

    walk(jsonDecode(json));
    return out;
  }
}
