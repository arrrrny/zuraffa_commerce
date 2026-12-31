import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_ui/zfa.dart';

import 'package:zuraffa_commerce/ui.dart' show CodeField;
import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';
import 'package:zuraffa_commerce_example/src/application/studio/studio_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/studio/studio_adapter.dart';
import 'package:zuraffa_commerce_example/src/presentation/studio/studio_view.dart';

/// A valid document: a root column with a text node and a hero slot.
String _json({
  String heading = 'Initial heading',
  String hero = 'Initial sale',
}) {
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
          slotParams: <String, Object?>{'title': hero},
        ),
      ],
    ),
    initialLocalParams: const <String, Object?>{},
  );
  return jsonEncode(document.toWire());
}

List<String> _contractIds(WidgetTester tester) => tester
    .widgetList<ZfaContractMarker>(find.byType(ZfaContractMarker))
    .map((marker) => marker.contractId)
    .toList();

/// A draft store whose upsert always fails, to reach the studio edit `Err`
/// path (the real adapter never returns an edit error on its own).
class _FailingDraftStore implements ZfaStoreAdapter<StudioDraft> {
  @override
  Future<Result<StudioDraft, AppFailure>> upsert(StudioDraft entity) async =>
      Err(AppFailure.storage(message: 'disk full'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// A sandbox that always answers with a fixed total, to pin the preview-total
/// banner arm.
class _FixedSandbox implements RuleSandboxPort {
  _FixedSandbox(this.totalMinor);

  final int totalMinor;

  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async => Ok(totalMinor);
}

void _editDocument(WidgetTester tester, String text) {
  final field = tester.widget<CodeField>(
    find.byKey(const Key('documentEditor')),
  );
  field.onChanged!(text);
}

void _editRule(WidgetTester tester, String text) {
  final field = tester.widget<CodeField>(find.byKey(const Key('ruleEditor')));
  field.onChanged!(text);
}

/// An intent that never dispatches: the preview controller's `dispatch` is a
/// deliberate no-op stub, so the test proves the wiring reaches it.
class _FakeIntent implements ZorphyIntentBase {}

void main() {
  testWidgets('workbench previews a valid document with a valid banner', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: StudioView(initialDocumentJson: _json())),
    );
    await tester.pumpAndSettle();

    expect(
      _contractIds(tester),
      containsAll(<String>['home.root', 'home.heading', 'home.hero']),
    );
    expect(find.textContaining('Hero: Initial sale'), findsOneWidget);
    expect(find.textContaining('Valid'), findsOneWidget);
    expect(find.textContaining('Invalid'), findsNothing);
  });

  testWidgets(
    'workbench flags an invalid initial document and shows no preview',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 1800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        MaterialApp(home: StudioView(initialDocumentJson: '{not json')),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('Invalid'), findsOneWidget);
      expect(find.textContaining('No valid preview yet'), findsOneWidget);
    },
  );

  testWidgets('a valid edit shows the diff panel with the changed nodes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: StudioView(initialDocumentJson: _json())),
    );
    await tester.pumpAndSettle();

    _editDocument(tester, _json(heading: 'Changed heading'));
    await tester.pumpAndSettle();

    expect(find.text('Changed nodes (by contractId):'), findsOneWidget);
    expect(find.byType(Chip), findsWidgets);
    expect(
      find.descendant(
        of: find.byType(Chip),
        matching: find.text('home.heading'),
      ),
      findsOneWidget,
    );
    expect(find.text('No pending node changes.'), findsNothing);

    // Editing the rule re-applies against the current document and keeps the
    // pending diff.
    _editRule(tester, 'tier:10');
    await tester.pumpAndSettle();
    expect(find.text('Changed nodes (by contractId):'), findsOneWidget);
  });

  testWidgets('an invalid edit after a valid one keeps the last preview', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: StudioView(initialDocumentJson: _json())),
    );
    await tester.pumpAndSettle();

    _editDocument(tester, '{not json');
    await tester.pumpAndSettle();

    expect(find.textContaining('Invalid'), findsOneWidget);
    expect(
      find.textContaining('Preview keeps the last valid document'),
      findsOneWidget,
    );
    expect(find.textContaining('Hero: Initial sale'), findsOneWidget);
    expect(find.text('No pending node changes.'), findsOneWidget);
  });

  testWidgets('a failing draft store surfaces as an edit error', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final failing = StudioService(
      port: const UiScreenDocumentStudioAdapter(),
      drafts: _FailingDraftStore(),
    );
    await tester.pumpWidget(MaterialApp(home: StudioView(service: failing)));
    await tester.pumpAndSettle();

    expect(find.textContaining('disk full'), findsOneWidget);
  });

  testWidgets('the banner shows the recomputed promo total', (tester) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: StudioView(
          promoEngine: PromoEngine(sandbox: _FixedSandbox(0)),
          initialRuleSnippet: 'tier:10',
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('promo total: 9000 minor'), findsOneWidget);
  });

  testWidgets('the preview controller exposes state and its dispatch stub', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(home: StudioView(initialDocumentJson: _json())),
    );
    await tester.pumpAndSettle();

    final renderer = tester.widget<UiScreenRenderer>(
      find.byType(UiScreenRenderer),
    );
    expect(renderer.controller.state, isNotNull);
    await expectLater(
      renderer.controller.dispatch(_FakeIntent(), ZfaContext.root()),
      throwsA(isA<UnimplementedError>()),
    );
  });
}
