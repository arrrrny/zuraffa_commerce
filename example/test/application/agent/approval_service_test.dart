import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/approval_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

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
  )).valueOrNull!;

  group('approval service spans', () {
    test('U44 approval operations emit spans with statuses', () async {
      final telemetry = Telemetry();
      final s = service(telemetry);

      final call = await propose(s);
      await s.approve(call.toolCallId);

      expect(telemetry.spans.map((span) => span.name), [
        'agent.approval.propose',
        'agent.approval.approve',
      ]);
      expect(telemetry.spans.every((span) => span.status == 'ok'), isTrue);
    });

    test('U44 a refused approval ends the span error', () async {
      final telemetry = Telemetry();
      final s = service(telemetry);

      await s.approve('missing');

      expect(telemetry.spans.single.status, 'error');
    });
  });
}
