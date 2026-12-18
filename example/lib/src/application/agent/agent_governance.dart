import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// Cost-cap and secret-scrubbing rules for the assistant.
final class AgentGovernance {
  /// Refuses [costMinor] when it would push [session] past its cap.
  Result<void, AppFailure> chargeCost(AgentSession session, int costMinor) {
    if (costMinor < 0) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'negative cost: $costMinor',
          violations: const [],
        ),
      );
    }
    final next = session.costSpentMinor + costMinor;
    if (next > session.costCapMinor) {
      return Err(
        AppFailure.policyDenied(
          message: 'cost cap exceeded: $next > ${session.costCapMinor}',
          code: 'agent.cost_cap',
        ),
      );
    }
    return const Ok<void, AppFailure>(null);
  }

  static final RegExp _keepPattern = RegExp(
    r'\b(?:SKU|ORD|ORDER|order|sku)-[A-Za-z0-9-]+',
  );

  /// Removes secrets from [text] while keeping SKUs and order ids.
  String scrub(String text) {
    final kept = <String, String>{};
    var index = 0;
    var out = text.replaceAllMapped(_keepPattern, (match) {
      final placeholder = '__KEEP${index++}__';
      kept[placeholder] = match.group(0)!;
      return placeholder;
    });
    out = out.replaceAll(
      RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+'),
      '[REDACTED_EMAIL]',
    );
    out = out.replaceAll(RegExp(r'(Bearer)\s+\S+'), r'$1 [REDACTED]');
    out = out.replaceAll(RegExp(r'\bsk-[A-Za-z0-9-]+'), '[REDACTED]');
    for (final entry in kept.entries) {
      out = out.replaceAll(entry.key, entry.value);
    }
    return out;
  }
}
