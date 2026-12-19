import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/approval_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

final class _BrokenStore implements ZfaStoreAdapter<ToolCall> {
  _BrokenStore(this._reads, {this.failReads = false, this.failWrites = false});

  final ZfaStoreAdapter<ToolCall> _reads;
  final bool failReads;
  final bool failWrites;

  @override
  ZorphyEntityDescriptor<ToolCall> get descriptor => _reads.descriptor;

  @override
  Future<Result<ToolCall?, AppFailure>> read(Object key) async => failReads
      ? Err(AppFailure.storage(message: 'read broke'))
      : _reads.read(key);

  @override
  Future<Result<ToolCall, AppFailure>> upsert(ToolCall entity) async =>
      failWrites
      ? Err(AppFailure.storage(message: 'write broke'))
      : _reads.upsert(entity);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late InMemoryZfaStore<ToolCall> calls;
  late List<String> cart;
  late List<String> transcript;
  var stock = 3;

  setUp(() {
    calls = InMemoryZfaStore<ToolCall>(
      store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
      descriptor: ToolCall.descriptor,
    );
    cart = <String>[];
    transcript = <String>[];
    stock = 3;
  });

  ToolApprovalService service(Telemetry telemetry) => ToolApprovalService(
    toolCalls: calls,
    addToCart: (sku) async {
      cart.add(sku);
      return const Ok<void, AppFailure>(null);
    },
    stockOf: (_) => stock,
    transcript: transcript.add,
    telemetry: telemetry,
  );

  Future<ToolCall> propose(ToolApprovalService s) async => (await s.propose(
    agentSessionId: 'agent-1',
    toolName: 'cart.add',
    argumentsJson: '{"sku":"SKU-1"}',
    context: ZfaContext.root(),
  )).valueOrNull!;

  group('approval service spans', () {
    test('U44 approval operations emit spans with statuses', () async {
      final telemetry = Telemetry();
      final s = service(telemetry);

      final call = await propose(s);
      await s.approve(call.toolCallId, ZfaContext.root());

      expect(telemetry.spans.map((span) => span.name), [
        'agent.approval.propose',
        'agent.approval.approve',
      ]);
      expect(telemetry.spans.every((span) => span.status == 'ok'), isTrue);
    });

    test('U44 a refused approval ends the span error', () async {
      final telemetry = Telemetry();
      final s = service(telemetry);

      await s.approve('missing', ZfaContext.root());

      expect(telemetry.spans.single.status, 'error');
    });

    test('U44 a broken store read is a typed failure', () async {
      final s = ToolApprovalService(
        toolCalls: _BrokenStore(calls, failReads: true),
        addToCart: (_) async => const Ok<void, AppFailure>(null),
        stockOf: (_) => 1,
        transcript: transcript.add,
      );

      expect(
        (await s.approve('x', ZfaContext.root())).errorOrNull,
        isA<AppFailure>(),
      );
      expect(
        (await s.reject('x', ZfaContext.root())).errorOrNull,
        isA<AppFailure>(),
      );
    });

    test('U44 a broken store write is a typed failure', () async {
      final backing = InMemoryZfaStore<ToolCall>(
        store: ZfaStore(registry: ZfaTypeRegistry([ToolCall.descriptor])),
        descriptor: ToolCall.descriptor,
      );
      await backing.upsert(
        ToolCall.fromTrusted(
          toolCallId: 'c1',
          agentSessionId: 'a',
          toolName: 'cart.add',
          argumentsJson: '{"sku":"S"}',
          state: 'proposed',
        ),
      );
      final s = ToolApprovalService(
        toolCalls: _BrokenStore(backing, failWrites: true),
        addToCart: (_) async => const Ok<void, AppFailure>(null),
        stockOf: (_) => 1,
        transcript: transcript.add,
      );

      final proposed = await s.propose(
        agentSessionId: 'a',
        toolName: 't',
        argumentsJson: '{}',
        context: ZfaContext.root(),
      );
      expect(proposed.errorOrNull, isA<AppFailure>());
      expect(
        (await s.approve('c1', ZfaContext.root())).errorOrNull,
        isA<AppFailure>(),
      );
      expect(
        (await s.reject('c1', ZfaContext.root())).errorOrNull,
        isA<AppFailure>(),
      );
    });

    test('U44 a failed cart add fails the approval', () async {
      final s = ToolApprovalService(
        toolCalls: calls,
        addToCart: (_) async => Err(AppFailure.storage(message: 'cart down')),
        stockOf: (_) => 1,
        transcript: transcript.add,
      );
      final call = await propose(s);

      final approved = await s.approve(call.toolCallId, ZfaContext.root());

      expect(approved.errorOrNull, isA<AppFailure>());
    });

    test('U44 rejecting an executed call is a typed failure', () async {
      final s = service(Telemetry());
      final call = await propose(s);
      await s.approve(call.toolCallId, ZfaContext.root());

      final rejected = await s.reject(call.toolCallId, ZfaContext.root());
      final missing = await s.reject('missing', ZfaContext.root());

      expect(rejected.errorOrNull, isA<AppFailure>());
      expect(missing.errorOrNull, isA<AppFailure>());
    });

    test('U44 a throwing transcript surfaces as an async error', () async {
      final s = ToolApprovalService(
        toolCalls: calls,
        addToCart: (_) async => const Ok<void, AppFailure>(null),
        stockOf: (_) => 1,
        transcript: (_) => throw StateError('transcript down'),
      );

      await expectLater(
        s.propose(
          agentSessionId: 'a',
          toolName: 't',
          argumentsJson: '{}',
          context: ZfaContext.root(),
        ),
        throwsStateError,
      );
    });
  });
}
