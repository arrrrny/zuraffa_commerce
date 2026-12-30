import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_ui/zfa.dart';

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
}
