import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';
import 'package:zuraffa_commerce_example/src/application/studio/studio_service.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

final class _EchoSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async => Ok(inputs['subtotalMinor'] ?? -1);
}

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

final class _FailingDraftStore implements ZfaStoreAdapter<StudioDraft> {
  _FailingDraftStore(this._reads);

  final ZfaStoreAdapter<StudioDraft> _reads;

  @override
  ZorphyEntityDescriptor<StudioDraft> get descriptor => _reads.descriptor;

  @override
  Future<Result<StudioDraft?, AppFailure>> read(Object key) => _reads.read(key);

  @override
  Future<Result<StudioDraft, AppFailure>> upsert(StudioDraft entity) async =>
      Err(AppFailure.storage(message: 'disk full'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final ctx = ZfaContext.root();
  const treeA =
      '{"id":"root","children":[{"id":"node-1","text":"A"},{"id":"node-2","text":"B"}]}';
  const treeB =
      '{"id":"root","children":[{"id":"node-1","text":"A"},{"id":"node-2","text":"B!"}]}';

  group('studio service', () {
    test('U34 a valid edit updates the preview tree', () async {
      final service = StudioService(port: _ScriptedStudio());

      final edited = await service.edit(
        draftId: 'd1',
        documentJson: treeA,
        ruleSnippet: 'tier:10',
        context: ctx,
      );

      expect(edited.valueOrNull?.lastValidTreeJson, treeA);
      expect(edited.valueOrNull?.valid, isTrue);
    });

    test(
      'U35 an invalid edit keeps the last valid tree and reports the path',
      () async {
        final port = _ScriptedStudio();
        final service = StudioService(port: port);
        await service.edit(
          draftId: 'd1',
          documentJson: treeA,
          ruleSnippet: 'tier:10',
          context: ctx,
        );
        port.valid = false;

        final edited = await service.edit(
          draftId: 'd1',
          documentJson: '{"id":"root","children":[',
          ruleSnippet: 'tier:10',
          context: ctx,
        );

        expect(edited.valueOrNull?.valid, isFalse);
        expect(
          edited.valueOrNull?.validationPath,
          contains('/root/children/1'),
        );
        expect(edited.valueOrNull?.lastValidTreeJson, treeA);
      },
    );

    test('U36 a one-node edit diffs exactly that node by stable id', () {
      final service = StudioService(port: _ScriptedStudio());

      final changed = service.diff(treeA, treeB, ctx).valueOrNull;

      expect(changed, ['node-2']);
    });

    test('U37 a rule snippet edit recomputes the promo preview', () async {
      final service = StudioService(
        port: _ScriptedStudio(),
        engine: PromoEngine(sandbox: _EchoSandbox()),
      );

      await service.edit(
        draftId: 'd1',
        documentJson: treeA,
        ruleSnippet: 'tier:10',
        context: ctx,
      );
      final first = service.lastPreviewTotalMinor(ctx).valueOrNull;
      await service.edit(
        draftId: 'd1',
        documentJson: treeA,
        ruleSnippet: 'tier:20',
        context: ctx,
      );

      expect(first, 9000);
      expect(service.lastPreviewTotalMinor(ctx).valueOrNull, 8000);
    });

    test('U38 the draft survives a restart', () async {
      final store = ZfaStore(
        registry: ZfaTypeRegistry([StudioDraft.descriptor]),
      );
      final drafts = InMemoryZfaStore<StudioDraft>(
        store: store,
        descriptor: StudioDraft.descriptor,
      );
      final first = StudioService(port: _ScriptedStudio(), drafts: drafts);
      await first.edit(
        draftId: 'd1',
        documentJson: treeA,
        ruleSnippet: 'tier:10',
        context: ctx,
      );

      final restarted = StudioService(
        port: _ScriptedStudio(),
        drafts: InMemoryZfaStore<StudioDraft>(
          store: store,
          descriptor: StudioDraft.descriptor,
        ),
      );
      final loaded = await restarted.load('d1', ctx);

      expect(loaded.valueOrNull?.lastValidTreeJson, treeA);
    });

    test('a failed draft persistence answers a typed failure', () async {
      final service = StudioService(
        port: _ScriptedStudio(),
        drafts: _FailingDraftStore(
          InMemoryZfaStore<StudioDraft>(
            store: ZfaStore(
              registry: ZfaTypeRegistry([StudioDraft.descriptor]),
            ),
            descriptor: StudioDraft.descriptor,
          ),
        ),
      );

      final edited = await service.edit(
        draftId: 'd1',
        documentJson: treeA,
        ruleSnippet: 'tier:10',
        context: ctx,
      );

      expect(edited.errorOrNull, isA<AppFailure>());
    });

    test('U44 an edit emits a span naming the draft and status', () async {
      final telemetry = Telemetry();
      final service = StudioService(
        port: _ScriptedStudio(),
        telemetry: telemetry,
      );

      await service.edit(
        draftId: 'd1',
        documentJson: treeA,
        ruleSnippet: 'tier:10',
        context: ctx,
      );

      final span = telemetry.spans.single;
      expect(span.name, 'studio.edit');
      expect(span.status, 'ok');
      expect(span.attributes['studio.draft_id'], 'd1');
    });

    test('U44 a diff emits a value span', () {
      final telemetry = Telemetry();
      final service = StudioService(
        port: _ScriptedStudio(),
        telemetry: telemetry,
      );

      service.diff(treeA, treeB, ctx).valueOrNull;

      expect(telemetry.spans.single.name, 'studio.diff');
      expect(telemetry.spans.single.status, 'ok');
    });

    test('U44 loading without a draft store ends the span error', () async {
      final telemetry = Telemetry();
      final service = StudioService(
        port: _ScriptedStudio(),
        telemetry: telemetry,
      );

      await service.load('d1', ctx);

      expect(telemetry.spans.single.status, 'error');
    });

    test('U44 loading a missing draft is a typed failure', () async {
      final drafts = InMemoryZfaStore<StudioDraft>(
        store: ZfaStore(registry: ZfaTypeRegistry([StudioDraft.descriptor])),
        descriptor: StudioDraft.descriptor,
      );
      final service = StudioService(port: _ScriptedStudio(), drafts: drafts);

      final loaded = await service.load('missing', ctx);

      expect(loaded.errorOrNull, isA<AppFailure>());
    });

    test('U44 a broken draft read is a typed failure', () async {
      final backing = InMemoryZfaStore<StudioDraft>(
        store: ZfaStore(registry: ZfaTypeRegistry([StudioDraft.descriptor])),
        descriptor: StudioDraft.descriptor,
      );
      final service = StudioService(
        port: _ScriptedStudio(),
        drafts: _ReadFailingDraftStore(backing),
      );

      final loaded = await service.load('d1', ctx);

      expect(loaded.errorOrNull, isA<AppFailure>());
    });
  });
}

final class _ReadFailingDraftStore implements ZfaStoreAdapter<StudioDraft> {
  _ReadFailingDraftStore(this._reads);

  final ZfaStoreAdapter<StudioDraft> _reads;

  @override
  ZorphyEntityDescriptor<StudioDraft> get descriptor => _reads.descriptor;

  @override
  Future<Result<StudioDraft?, AppFailure>> read(Object key) async =>
      Err(AppFailure.storage(message: 'read broke'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
