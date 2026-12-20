import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/approval_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

void main() {
  late ZfaStore store;
  late InMemoryZfaStore<ToolCall> calls;
  late List<String> cart;
  late List<String> transcript;
  var stock = 3;

  setUp(() {
    store = ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor]));
    calls = InMemoryZfaStore<ToolCall>(
      store: store,
      descriptor: ToolCall.descriptor,
    );
    cart = <String>[];
    transcript = <String>[];
    stock = 3;
  });

  ToolApprovalService service() => ToolApprovalService(
    toolCalls: calls,
    addToCart: (sku) async {
      cart.add(sku);
      return const Ok<void, AppFailure>(null);
    },
    stockOf: (_) => stock,
    transcript: transcript.add,
  );

  Future<ToolCall> propose(ToolApprovalService s) async => (await s.propose(
    agentSessionId: 'agent-1',
    toolName: 'cart.add',
    argumentsJson: '{"sku":"SKU-1"}',
    context: ZfaContext.root(),
  )).valueOrNull!;

  group('tool approval', () {
    test('U11 approving a proposal adds its product exactly once', () async {
      final s = service();
      final call = await propose(s);

      await s.approve(call.toolCallId, context: ZfaContext.root());

      expect(cart, ['SKU-1']);
      expect(
        (await calls.read(call.toolCallId)).valueOrNull?.state,
        'executed',
      );
    });

    test('U12 a second approval of the same call is a no-op', () async {
      final s = service();
      final call = await propose(s);
      await s.approve(call.toolCallId, context: ZfaContext.root());

      await s.approve(call.toolCallId, context: ZfaContext.root());

      expect(cart, ['SKU-1']);
    });

    test('U13 rejecting leaves the cart unchanged', () async {
      final s = service();
      final call = await propose(s);

      await s.reject(call.toolCallId, context: ZfaContext.root());

      expect(cart, isEmpty);
      expect(
        (await calls.read(call.toolCallId)).valueOrNull?.state,
        'rejected',
      );
    });

    test('U14 a stock change before execution fails the add with a typed '
        'result', () async {
      final s = service();
      final call = await propose(s);
      stock = 0;

      final result = await s.approve(
        call.toolCallId,
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<AppFailure>());
      expect(cart, isEmpty);
      expect((await calls.read(call.toolCallId)).valueOrNull?.state, 'failed');
    });

    test('U15 the transcript records the rejection', () async {
      final s = service();
      final call = await propose(s);

      await s.reject(call.toolCallId, context: ZfaContext.root());

      expect(transcript, isNotEmpty);
      expect(transcript.last, contains('rejected'));
    });
  });

  group('hardening', () {
    test('two concurrent approvals execute the add once', () async {
      final s = service();
      final call = await propose(s);

      await Future.wait([
        s.approve(call.toolCallId, context: ZfaContext.root()),
        s.approve(call.toolCallId, context: ZfaContext.root()),
      ]);

      expect(cart, ['SKU-1']);
    });

    test('a failed persistence answers a typed failure', () async {
      final broken = InMemoryZfaStore<ToolCall>(
        store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
        descriptor: ToolCall.descriptor,
      );
      final s = ToolApprovalService(
        toolCalls: _FailingUpsertAdapter(broken),
        addToCart: (sku) async {
          cart.add(sku);
          return const Ok<void, AppFailure>(null);
        },
        stockOf: (_) => 3,
        transcript: transcript.add,
      );
      final call = await propose(s);

      final result = await s.approve(
        call.toolCallId,
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<AppFailure>());
    });

    test('a second approval answers a typed failure', () async {
      final s = service();
      final call = await propose(s);
      await s.approve(call.toolCallId, context: ZfaContext.root());

      final second = await s.approve(
        call.toolCallId,
        context: ZfaContext.root(),
      );

      expect(second.errorOrNull, isA<AppFailure>());
      expect(cart, ['SKU-1']);
    });

    test('a non-string sku argument is a typed failure, not a crash', () async {
      final s = service();
      final call = (await s.propose(
        agentSessionId: 'agent-1',
        toolName: 'cart.add',
        argumentsJson: '{"sku": 5}',
        context: ZfaContext.root(),
      )).valueOrNull!;

      final result = await s.approve(
        call.toolCallId,
        context: ZfaContext.root(),
      );

      expect(result.errorOrNull, isA<AppFailure>());
      expect(cart, isEmpty);
    });

    test('ids do not collide across instances', () async {
      final first = await propose(service());
      final second = await propose(service());

      expect(first.toolCallId, isNot(second.toolCallId));
    });

    test(
      'U7 a proposal is recorded but never executed before approval',
      () async {
        final s = service();

        final call = await propose(s);

        expect(cart, isEmpty);
        expect(
          (await calls.read(call.toolCallId)).valueOrNull?.state,
          'proposed',
        );
      },
    );
  });
}

final class _FailingUpsertAdapter implements ZfaStoreAdapter<ToolCall> {
  _FailingUpsertAdapter(this._reads);

  final ZfaStoreAdapter<ToolCall> _reads;
  int _writes = 0;

  @override
  ZorphyEntityDescriptor<ToolCall> get descriptor => _reads.descriptor;

  @override
  Future<Result<ToolCall?, AppFailure>> read(Object key) => _reads.read(key);

  @override
  Future<Result<ToolCall, AppFailure>> upsert(ToolCall entity) async {
    _writes++;
    if (_writes > 1) {
      return Err(AppFailure.storage(message: 'disk full'));
    }
    return _reads.upsert(entity);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
