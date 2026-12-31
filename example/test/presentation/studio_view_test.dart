import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_ui/zfa.dart';

import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';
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

/// A valid document with an extra footer node, so a diff against [_json] is
/// non-empty and exercises the changed-node chip panel.
String _jsonWithFooter() {
  final document = UiScreenDocument.fromTrusted(
    screenId: 'home',
    title: 'Home',
    schemaVersion: 1,
    root: ZfaColumnNode.fromTrusted(
      contractId: 'home.root',
      children: <UiNode>[
        ZfaTextNode.fromTrusted(
          contractId: 'home.heading',
          text: 'Initial heading',
        ),
        SlotUiNode.fromTrusted(
          contractId: 'home.hero',
          slotName: 'hero',
          slotParams: <String, Object?>{'title': 'Initial sale'},
        ),
        ZfaTextNode.fromTrusted(contractId: 'home.footer', text: 'Footer'),
      ],
    ),
    initialLocalParams: const <String, Object?>{},
  );
  return jsonEncode(document.toWire());
}

/// A scripted [RuleSandboxPort] returning a fixed total, so the preview banner
/// can show a computed total without the wasm runtime.
class _FakeSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async => Ok(4242);
}

List<String> _contractIds(WidgetTester tester) => tester
    .widgetList<ZfaContractMarker>(find.byType(ZfaContractMarker))
    .map((marker) => marker.contractId)
    .toList();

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

  testWidgets('a new valid edit shows a non-empty diff and changed-node chips',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final view = StudioView(initialDocumentJson: _json());
    await tester.pumpWidget(MaterialApp(home: view));
    await tester.pumpAndSettle();

    view.updateDocument(_jsonWithFooter());
    await tester.pumpAndSettle();

    expect(find.textContaining('Changed nodes (by contractId):'), findsOneWidget);
    expect(find.textContaining('home.footer'), findsOneWidget);
  });

  testWidgets('an invalid edit after a valid one keeps the last valid preview',
      (tester) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final view = StudioView(initialDocumentJson: _json());
    await tester.pumpWidget(MaterialApp(home: view));
    await tester.pumpAndSettle();

    // a valid edit first, so the last-valid tree exists
    view.updateDocument(_json(heading: 'First valid edit'));
    await tester.pumpAndSettle();

    // then an invalid edit: keeps the last valid preview, reports the path
    view.updateDocument('{not json');
    await tester.pumpAndSettle();

    expect(find.textContaining('Invalid'), findsOneWidget);
    expect(find.textContaining('No valid preview yet'), findsNothing);
  });

  testWidgets('editing the promo rule re-evaluates the draft', (tester) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final view = StudioView(initialDocumentJson: _json());
    await tester.pumpWidget(MaterialApp(home: view));
    await tester.pumpAndSettle();

    view.updateRule('tier:10');
    await tester.pumpAndSettle();

    expect(find.textContaining('Valid'), findsOneWidget);
  });

  testWidgets('a computed promo total shows in the banner', (tester) async {
    tester.view.physicalSize = const Size(1400, 1800);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    final engine = PromoEngine(
      sandbox: _FakeSandbox(),
      timeout: const Duration(seconds: 2),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: StudioView(
          initialDocumentJson: _json(),
          initialRuleSnippet: 'wasm:AGFzbQEAAAABBgFgAX4BfgMCAQAHCwEHY29tcHV0ZQAACg4BDAAgAELVAH5C5AB_Cw==',
          promoEngine: engine,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('promo total: 4242 minor'), findsOneWidget);
  });
}