import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/studio/studio_service.dart';

final class _ScriptedStudio implements StudioPort {
  bool valid = true;
  int calls = 0;

  @override
  Future<Result<String, AppFailure>> validate(String documentJson) async {
    calls++;
    if (valid) return Ok(documentJson);
    return Err(
      AppFailure.boundaryViolation(
        message: 'invalid at /root/children/1/text',
        violations: const [],
      ),
    );
  }
}

void main() {
  const treeA = '{"id":"root","children":[{"id":"node-1","text":"A"},{"id":"node-2","text":"B"}]}';
  const treeB = '{"id":"root","children":[{"id":"node-1","text":"A"},{"id":"node-2","text":"B!"}]}';

  group('studio service', () {
    test('U34 a valid edit updates the preview tree', () async {
      final service = StudioService(port: _ScriptedStudio());

      final edited = await service.edit(
        draftId: 'd1',
        documentJson: treeA,
        ruleSnippet: 'tier:10',
      );

      expect(edited.valueOrNull?.lastValidTreeJson, treeA);
      expect(edited.valueOrNull?.valid, isTrue);
    });

    test('U35 an invalid edit keeps the last valid tree and reports the path',
        () async {
      final port = _ScriptedStudio();
      final service = StudioService(port: port);
      await service.edit(
        draftId: 'd1',
        documentJson: treeA,
        ruleSnippet: 'tier:10',
      );
      port.valid = false;

      final edited = await service.edit(
        draftId: 'd1',
        documentJson: '{"id":"root","children":[',
        ruleSnippet: 'tier:10',
      );

      expect(edited.valueOrNull?.valid, isFalse);
      expect(edited.valueOrNull?.validationPath, contains('/root/children/1'));
      expect(edited.valueOrNull?.lastValidTreeJson, treeA);
    });

    test('U36 a one-node edit diffs exactly that node by stable id', () {
      final service = StudioService(port: _ScriptedStudio());

      final changed = service.diff(treeA, treeB);

      expect(changed, ['node-2']);
    });
  });
}
