import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/ui.dart' show CodeField;
import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';
import 'package:zuraffa_commerce_example/src/application/studio/studio_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/presentation/studio/studio_view.dart';
import 'package:zuraffa_ui/zfa.dart';

/// A valid document: a root column with a text node and a hero slot.
String _validDoc({String heading = 'Initial heading'}) {
  final document = UiScreenDocument.fromTrusted(
    screenId: 'home',
    title: 'Home',
    schemaVersion: 1,
    root: ZfaColumnNode.fromTrusted(
      contractId: 'home.root',
      children: <UiNode>[
        ZfaTextNode.fromTrusted(contractId: 'home.heading', text: heading),
        SlotUiNode.fromTrusted(
          contractId: 'home.hero',
          slotName: 'hero',
          slotParams: <String, Object?>{'title': 'Initial sale'},
        ),
      ],
    ),
    initialLocalParams: const <String, Object?>{},
  );
  return jsonEncode(document.toWire());
}

/// A draft store whose every upsert fails, to drive the edit-failure branch
/// of `StudioView._apply` (a typed `Err` from `StudioService.edit`).
final class _FailingDraftStore implements ZfaStoreAdapter<StudioDraft> {
  _FailingDraftStore(this._reads);

  final ZfaStoreAdapter<StudioDraft> _reads;

  @override
  ZorphyEntityDescriptor<StudioDraft> get descriptor => _reads.descriptor;

  @override
  Future<Result<StudioDraft?, AppFailure>> read(Object key) => _reads.read(key);

  @override
  Future<Result<StudioDraft, AppFailure>> upsert(StudioDraft entity) async =>
      Err(AppFailure.storage(message: 'persistence down'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A validation seam that accepts any JSON object as valid and echoes it back
/// as the canonical tree, to drive `_parseValid`'s fold-error branch with a
/// canonical JSON object that is not a well-formed `UiScreenDocument`.
final class _AcceptsPort implements StudioPort {
  @override
  Future<Result<String, AppFailure>> validate(String documentJson) async =>
      Ok(documentJson);
}

/// An identity sandbox so a `tier:` rule can be evaluated without the native
/// runtime (the tier path never calls the sandbox; the stub keeps the engine
/// constructible).
final class _EchoSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async => Ok(inputs['subtotalMinor'] ?? 0);
}

/// Fires the rule editor's change the way a keystroke would.
Future<void> _fireRule(WidgetTester tester, String rule) async {
  final field = tester.widget<CodeField>(find.byKey(const Key('ruleEditor')));
  field.onChanged!(rule);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('editing the rule snippet re-runs the apply pipeline '
      '(issue #176 coverage)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(home: StudioView(initialDocumentJson: _validDoc())),
    );
    await tester.pumpAndSettle();

    await _fireRule(tester, 'tier:10');

    expect(find.textContaining('Valid'), findsWidgets);
  });

  testWidgets('a valid promo edit shows the recomputed total in the banner '
      '(issue #176 coverage)', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: StudioView(
          initialDocumentJson: _validDoc(),
          initialRuleSnippet: 'tier:10',
          promoEngine: PromoEngine(sandbox: _EchoSandbox()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('promo total'), findsOneWidget);
  });

  testWidgets('a failing draft store surfaces the typed edit failure '
      '(issue #176 coverage)', (tester) async {
    final drafts = _FailingDraftStore(
      InMemoryZfaStore<StudioDraft>(
        store: ZfaStore(registry: ZfaTypeRegistry([StudioDraft.descriptor])),
        descriptor: StudioDraft.descriptor,
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: StudioView(initialDocumentJson: _validDoc(), drafts: drafts),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('persistence down'), findsOneWidget);
  });

  testWidgets(
    'a valid-but-boundary-invalid canonical tree falls back to no preview '
    'through _parseValid (issue #176 coverage)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StudioView(
            initialDocumentJson: '{"not":"a document"}',
            port: _AcceptsPort(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('No valid preview yet'), findsOneWidget);
    },
  );
}
