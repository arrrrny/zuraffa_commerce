import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_ui/zfa.dart';

import 'package:zuraffa_commerce_example/src/infrastructure/studio/studio_adapter.dart';
import 'package:zuraffa_commerce_example/src/application/studio/studio_service.dart';

/// A valid two-node storefront document: a root column holding one text node
/// whose scalar `text` is the editable value.
UiScreenDocument _document(String heading) => UiScreenDocument.fromTrusted(
  screenId: 'home',
  title: 'Home',
  schemaVersion: 1,
  root: ZfaColumnNode.fromTrusted(
    contractId: 'home.root',
    children: <UiNode>[
      ZfaTextNode.fromTrusted(contractId: 'home.heading', text: heading),
    ],
  ),
  initialLocalParams: const <String, Object?>{},
);

String _json(UiScreenDocument document) => jsonEncode(document.toWire());

/// The wire map of a valid document, for building invalid variants.
Map<String, Object?> _wire(UiScreenDocument document) =>
    jsonDecode(jsonEncode(document.toWire())) as Map<String, Object?>;

Map<String, Object?> _withDuplicateContractId() {
  final wire = _wire(_document('Hello'));
  final root = wire['root']! as Map<String, Object?>;
  final children = root['children']! as List<Object?>;
  final duplicate = Map<String, Object?>.of(
    children.first as Map<String, Object?>,
  );
  children.add(duplicate);
  return wire;
}

Map<String, Object?> _withEmptyContractId() {
  final wire = _wire(_document('Hello'));
  final root = wire['root']! as Map<String, Object?>;
  final children = root['children']! as List<Object?>;
  (children.first as Map<String, Object?>)['contractId'] = '';
  return wire;
}

Map<String, Object?> _withFutureSchemaVersion() {
  final wire = _wire(_document('Hello'));
  wire['schemaVersion'] = 999;
  return wire;
}

void main() {
  const adapter = UiScreenDocumentStudioAdapter();
  final ctx = ZfaContext.root();

  group('UiScreenDocumentStudioAdapter validates at the fleet boundary', () {
    test('a valid document is accepted and canonicalized', () async {
      final input = _json(_document('Hello'));
      final result = await adapter.validate(input);
      final canonical = result.valueOrNull;
      expect(canonical, isNotNull);
      // The canonical wire re-parses to the same document (round-trip stable).
      final reparsed = const UiScreenBoundaryParser().parse(
        jsonDecode(canonical!) as Map<String, Object?>,
      );
      expect(reparsed.isOk, isTrue);
      expect(canonical, input);
    });

    test('malformed JSON is a typed failure at the root', () async {
      final result = await adapter.validate('{not json');
      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.message, contains('valid JSON'));
      expect(result.errorOrNull?.message, contains('/'));
    });

    test('a non-object JSON document is a typed failure at the root', () async {
      final result = await adapter.validate('[1,2,3]');
      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.message, contains('a JSON object'));
    });

    test('a duplicate contractId is a typed failure naming the path', () async {
      final result = await adapter.validate(
        jsonEncode(_withDuplicateContractId()),
      );
      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.message, contains('duplicate_contract_id'));
      expect(result.errorOrNull?.message, contains('contractId'));
    });

    test('an empty contractId is a typed failure', () async {
      final result = await adapter.validate(jsonEncode(_withEmptyContractId()));
      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.message, contains('empty_contract_id'));
    });

    test('an unsupported schemaVersion is a typed failure', () async {
      final result = await adapter.validate(
        jsonEncode(_withFutureSchemaVersion()),
      );
      expect(result.isErr, isTrue);
      expect(
        result.errorOrNull?.message,
        contains('unsupported_schema_version'),
      );
    });
  });

  group('StudioService with the real adapter', () {
    test(
      'a valid edit previews and a one-node edit diffs by contractId',
      () async {
        final service = StudioService(port: adapter);
        final base = _json(_document('Hello'));

        final first = await service.edit(
          draftId: 'd1',
          documentJson: base,
          ruleSnippet: '',
          context: ctx,
        );
        expect(first.valueOrNull?.valid, isTrue);
        final canonicalBase = first.valueOrNull!.lastValidTreeJson!;

        final edited = _json(_document('Goodbye'));
        final second = await service.edit(
          draftId: 'd1',
          documentJson: edited,
          ruleSnippet: '',
          context: ctx,
        );
        expect(second.valueOrNull?.valid, isTrue);
        final canonicalEdited = second.valueOrNull!.lastValidTreeJson!;

        final changed = service.diff(canonicalBase, canonicalEdited, ctx);
        expect(changed.valueOrNull, <String>['home.heading']);
      },
    );

    test(
      'an invalid edit keeps the last valid tree and reports the path',
      () async {
        final service = StudioService(port: adapter);
        await service.edit(
          draftId: 'd1',
          documentJson: _json(_document('Hello')),
          ruleSnippet: '',
          context: ctx,
        );
        final kept = (await service.edit(
          draftId: 'd1',
          documentJson: jsonEncode(_withEmptyContractId()),
          ruleSnippet: '',
          context: ctx,
        )).valueOrNull!;
        expect(kept.valid, isFalse);
        expect(kept.validationPath, isNotNull);
        expect(kept.validationPath, contains('contractId'));
        // the last valid tree is unchanged
        expect(kept.lastValidTreeJson, isNotNull);
      },
    );
  });
}
