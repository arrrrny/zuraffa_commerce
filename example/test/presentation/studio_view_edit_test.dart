import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ui.dart' show CodeField;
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

/// Fires the document editor's change the way a keystroke would: the
/// CodeField only forwards `onChanged` from re_editor on real input, so the
/// test invokes the field's callback with the new document text. The pipeline
/// under test (StudioView edit handling, service, diff, preview) is real.
Future<void> _editDocument(WidgetTester tester, String json) async {
  final field = tester.widget<CodeField>(
    find.byKey(const Key('documentEditor')),
  );
  field.onChanged!(json);
  await tester.pumpAndSettle();
}

/// Drives the StudioView edit pipeline with the real service (no promo engine),
/// covering the valid/invalid edit branches, the null last-valid first edit,
/// and the diff panel — issue #176 coverage.
void main() {
  testWidgets(
    'a valid document edit shows the diff panel and valid preview '
    '(issue #176 coverage)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StudioView(initialDocumentJson: _validDoc()),
        ),
      );
      await tester.pumpAndSettle();

      await _editDocument(tester, _validDoc(heading: 'Edited heading'));

      expect(find.textContaining('Edited heading'), findsWidgets);
      expect(find.textContaining('Changed nodes'), findsOneWidget);
      expect(find.textContaining('Valid'), findsWidgets);
    },
  );

  testWidgets(
    'an invalid edit after a valid one keeps the last valid preview and path '
    '(issue #176 coverage)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StudioView(initialDocumentJson: _validDoc()),
        ),
      );
      await tester.pumpAndSettle();

      await _editDocument(tester, _validDoc(heading: 'First valid'));
      expect(find.textContaining('First valid'), findsWidgets);

      await _editDocument(tester, '{not json');
      expect(find.textContaining('Invalid'), findsOneWidget);
      expect(find.textContaining('Preview keeps the last valid document'),
          findsOneWidget);
      expect(find.textContaining('First valid'), findsWidgets);
    },
  );

  testWidgets(
    'the first valid edit after an invalid seed covers the null last-valid '
    'branch (issue #176 coverage)',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: StudioView(initialDocumentJson: '{not json'),
        ),
      );
      await tester.pumpAndSettle();

      await _editDocument(tester, _validDoc(heading: 'Recovered'));

      expect(find.textContaining('Recovered'), findsWidgets);
      expect(find.textContaining('Valid'), findsWidgets);
    },
  );
}