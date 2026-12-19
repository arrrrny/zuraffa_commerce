import 'dart:async';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

/// The WASM sandbox seam for merchant-authored rule scripts.
abstract interface class RuleSandboxPort {
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  );
}

/// Evaluates promo and VAT rules: known rule kinds are computed here, while
/// arbitrary merchant scripts run in the time-bounded [RuleSandboxPort].
final class PromoEngine {
  PromoEngine({
    required this.sandbox,
    this.timeout = const Duration(seconds: 2),
    this.telemetry,
  });

  /// VAT rates in basis points, by region; unknown regions fall back to 0.
  static const Map<String, int> vatBasisPoints = <String, int>{
    'DE': 1900,
    'TR': 2000,
    'GB': 2000,
    'JP': 1000,
    'US': 0,
  };

  final RuleSandboxPort sandbox;
  final Duration timeout;
  final Telemetry? telemetry;

  /// Evaluates [source] (`tier:<percent>`, `vat:<region>`, `wasm:<script>`)
  /// against [subtotalMinor] for [regionCode].
  Future<
    Result<({int totalMinor, int discountMinor, int taxMinor}), AppFailure>
  >
  evaluate({
    required String source,
    required String regionCode,
    required int subtotalMinor,
  }) => tracedResult(telemetry, 'sandbox.evaluate', () async {
    if (source.startsWith('tier:')) {
      final percent = int.tryParse(source.substring('tier:'.length));
      if (percent == null || percent < 0 || percent > 100) {
        return Err(
          AppFailure.boundaryViolation(
            message: 'tier percent out of range: $source',
            violations: const [],
          ),
        );
      }
      final discount = subtotalMinor * percent ~/ 100;
      return Ok((
        totalMinor: subtotalMinor - discount,
        discountMinor: discount,
        taxMinor: 0,
      ));
    }
    if (source.startsWith('vat:')) {
      final region = source.substring('vat:'.length).toUpperCase();
      final rate = vatBasisPoints[region] ?? 0;
      final tax = subtotalMinor * rate ~/ 10000;
      return Ok((
        totalMinor: subtotalMinor + tax,
        discountMinor: 0,
        taxMinor: tax,
      ));
    }
    if (source.startsWith('wasm:')) {
      try {
        final result = await sandbox
            .evaluate(source, <String, int>{'subtotalMinor': subtotalMinor})
            .timeout(timeout);
        switch (result) {
          case Err(:final failure):
            return Err(failure);
          case Ok(:final value):
            return Ok((totalMinor: value, discountMinor: 0, taxMinor: 0));
        }
      } on TimeoutException {
        return Err(
          AppFailure.timeout(
            message:
                'rule evaluation timeout after ${timeout.inMilliseconds}ms',
          ),
        );
      } on Object catch (error) {
        return Err(
          AppFailure.unexpected(message: 'rule evaluation failed: $error'),
        );
      }
    }
    return Err(
      AppFailure.boundaryViolation(
        message: 'unknown rule source: $source',
        violations: const [],
      ),
    );
  }, attributes: <String, String>{'sandbox.rule': source.split(':').first});
}
