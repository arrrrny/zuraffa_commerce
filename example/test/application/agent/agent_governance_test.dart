import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/agent/agent_governance.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

void main() {
  AgentSession session({required int spent, required int cap}) =>
      AgentSession.fromTrusted(
        agentSessionId: 'agent-1',
        persona: 'concierge',
        marketCode: 'DE',
        currencyCode: 'EUR',
        costSpentMinor: spent,
        costCapMinor: cap,
        startedAt: DateTime.utc(2026, 12, 18),
      );

  group('agent governance', () {
    test('U8 the cost cap refuses a call that would exceed it, before '
        'execution', () {
      final governance = AgentGovernance();

      final refused = governance.chargeCost(session(spent: 990, cap: 1000), 20);
      final allowed = governance.chargeCost(session(spent: 980, cap: 1000), 20);

      expect(refused.errorOrNull, isA<AppFailure>());
      expect(refused.errorOrNull?.message, contains('cost cap'));
      expect(allowed.errorOrNull, isNull);
    });

    test('U9 the scrubber removes the secret but keeps SKUs and order ids', () {
      final governance = AgentGovernance();
      const text =
          'customer ada@example.com paid with Bearer sk-live-123 for '
          'SKU-9 on order-77';

      final scrubbed = governance.scrub(text);

      expect(scrubbed, isNot(contains('ada@example.com')));
      expect(scrubbed, isNot(contains('sk-live-123')));
      expect(scrubbed, contains('SKU-9'));
      expect(scrubbed, contains('order-77'));
    });

    test('a literal placeholder in the input is not swapped for a kept '
        'token', () {
      final governance = AgentGovernance();

      final scrubbed = governance.scrub('__KEEP0__ buys SKU-9');

      expect(scrubbed, startsWith('__KEEP0__'));
      expect(scrubbed, contains('SKU-9'));
    });

    test('lowercase bearer and sk- secrets are redacted', () {
      final governance = AgentGovernance();

      final scrubbed = governance.scrub('paid with bearer sk-live-1');

      expect(scrubbed.toLowerCase(), isNot(contains('sk-live-1')));
      expect(scrubbed.toLowerCase(), isNot(contains('bearer sk')));
    });

    test('U44 a negative cost is refused at the boundary', () {
      final governance = AgentGovernance();

      final refused = governance.chargeCost(session(spent: 0, cap: 100), -1);

      expect(refused.errorOrNull, isA<AppFailure>());
      expect(refused.errorOrNull?.message, contains('negative cost'));
    });
  });
}
