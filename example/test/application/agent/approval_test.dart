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
  )).valueOrNull!;

  group('tool approval', () {
    test('U11 approving a proposal adds its product exactly once', () async {
      final s = service();
      final call = await propose(s);

      await s.approve(call.toolCallId);

      expect(cart, ['SKU-1']);
      expect(
        (await calls.read(call.toolCallId)).valueOrNull?.state,
        'executed',
      );
    });

    test('U12 a second approval of the same call is a no-op', () async {
      final s = service();
      final call = await propose(s);
      await s.approve(call.toolCallId);

      await s.approve(call.toolCallId);

      expect(cart, ['SKU-1']);
    });

    test('U13 rejecting leaves the cart unchanged', () async {
      final s = service();
      final call = await propose(s);

      await s.reject(call.toolCallId);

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

      final result = await s.approve(call.toolCallId);

      expect(result.errorOrNull, isA<AppFailure>());
      expect(cart, isEmpty);
      expect((await calls.read(call.toolCallId)).valueOrNull?.state, 'failed');
    });

    test('U15 the transcript records the rejection', () async {
      final s = service();
      final call = await propose(s);

      await s.reject(call.toolCallId);

      expect(transcript, isNotEmpty);
      expect(transcript.last, contains('rejected'));
    });
  });
}
