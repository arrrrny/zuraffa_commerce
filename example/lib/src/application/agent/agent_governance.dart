import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

/// Cost-cap and secret-scrubbing rules for the assistant.
final class AgentGovernance {
  AgentGovernance({this.telemetry});

  final Telemetry? telemetry;

  /// Refuses [costMinor] when it would push [session] past its cap.
  Result<void, AppFailure> chargeCost(AgentSession session, int costMinor) =>
      tracedResultSync(
        telemetry,
        'agent.governance.charge',
        () {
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
        },
        attributes: <String, String>{
          'agent.cost_minor': '$costMinor',
          'agent.cost_cap_minor': '${session.costCapMinor}',
        },
      );

  static final RegExp _keepPattern = RegExp(
    r'\b(?:SKU|ORD|ORDER|order|sku)-[A-Za-z0-9-]+',
  );
  static final RegExp _emailPattern = RegExp(r'[\w.+-]+@[\w-]+\.[\w.]+');
  static final RegExp _bearerPattern = RegExp(
    r'(Bearer)\s+\S+',
    caseSensitive: false,
  );
  static final RegExp _apiKeyPattern = RegExp(
    r'\bsk-[A-Za-z0-9-]+',
    caseSensitive: false,
  );

  int _scrubSequence = 0;

  /// Removes secrets from [text] while keeping SKUs and order ids.
  String scrub(String text) {
    // A per-call placeholder that cannot occur in the input: a literal
    // `__KEEP0__` in [text] can never be swapped for a kept token.
    var marker = '__KEEP${_scrubSequence++}_';
    while (text.contains(marker)) {
      marker = '__KEEP${_scrubSequence++}_';
    }
    final kept = <String, String>{};
    var index = 0;
    var out = text.replaceAllMapped(_keepPattern, (match) {
      final placeholder = '$marker${index++}__';
      kept[placeholder] = match.group(0)!;
      return placeholder;
    });
    out = out.replaceAll(_emailPattern, '[REDACTED_EMAIL]');
    out = out.replaceAllMapped(
      _bearerPattern,
      (match) => '${match.group(1)} [REDACTED]',
    );
    out = out.replaceAll(_apiKeyPattern, '[REDACTED]');
    for (final entry in kept.entries) {
      out = out.replaceAll(entry.key, entry.value);
    }
    return out;
  }
}
