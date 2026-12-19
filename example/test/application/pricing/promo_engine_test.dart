import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

final class _HangingSandbox implements RuleSandboxPort {
  final Completer<Result<int, AppFailure>> _pending =
      Completer<Result<int, AppFailure>>();

  Completer<Result<int, AppFailure>> get pending => _pending;

  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) => _pending.future;
}

final class _RefusingSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async =>
      Err(AppFailure.policyDenied(message: 'host function not allowed: fetch'));
}

final class _EchoSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async => Ok(inputs['subtotalMinor'] ?? -1);
}

final class _ThrowingSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async => throw StateError('sandbox threw');
}

void main() {
  group('promo engine', () {
    test('U30 the tier-discount rule computes the discounted total', () async {
      final engine = PromoEngine(sandbox: _EchoSandbox());

      final outcome = await engine.evaluate(
        source: 'tier:10',
        regionCode: 'US',
        subtotalMinor: 10000,
      );

      final value = outcome.valueOrNull!;
      expect(value.discountMinor, 1000);
      expect(value.totalMinor, 9000);
    });

    test('U31 the VAT rule applies the region\'s rate', () async {
      final engine = PromoEngine(sandbox: _EchoSandbox());

      final outcome = await engine.evaluate(
        source: 'vat:DE',
        regionCode: 'DE',
        subtotalMinor: 10000,
      );

      final value = outcome.valueOrNull!;
      expect(value.taxMinor, 1900);
      expect(value.totalMinor, 11900);
    });

    test('U32 a non-terminating rule is torn down at the bound with a typed '
        'timeout', () async {
      final hanging = _HangingSandbox();
      final engine = PromoEngine(
        sandbox: hanging,
        timeout: const Duration(milliseconds: 20),
      );

      final outcome = await engine.evaluate(
        source: 'wasm:spin',
        regionCode: 'US',
        subtotalMinor: 10000,
      );
      hanging.pending.complete(const Ok(0));

      expect(outcome.errorOrNull, isA<AppFailure>());
      expect(outcome.errorOrNull?.message, contains('timeout'));
    });

    test('U33 a host function outside the allow-list is refused', () async {
      final engine = PromoEngine(sandbox: _RefusingSandbox());

      final outcome = await engine.evaluate(
        source: 'wasm:fetch',
        regionCode: 'US',
        subtotalMinor: 10000,
      );

      expect(outcome.errorOrNull, isA<AppFailure>());
      expect(outcome.errorOrNull?.message, contains('fetch'));
    });

    test('U44 a rule emits a span naming its kind and status', () async {
      final telemetry = Telemetry();
      final engine = PromoEngine(sandbox: _EchoSandbox(), telemetry: telemetry);

      await engine.evaluate(
        source: 'tier:10',
        regionCode: 'US',
        subtotalMinor: 1000,
      );

      final span = telemetry.spans.single;
      expect(span.name, 'sandbox.evaluate');
      expect(span.status, 'ok');
      expect(span.attributes['sandbox.rule'], 'tier');
    });

    test('U44 an unknown rule ends its span error', () async {
      final telemetry = Telemetry();
      final engine = PromoEngine(sandbox: _EchoSandbox(), telemetry: telemetry);

      await engine.evaluate(
        source: 'garbage',
        regionCode: 'US',
        subtotalMinor: 1000,
      );

      expect(telemetry.spans.single.status, 'error');
    });

    test('U44 an out-of-range tier is a typed failure', () async {
      final engine = PromoEngine(sandbox: _EchoSandbox());

      final outcome = await engine.evaluate(
        source: 'tier:101',
        regionCode: 'US',
        subtotalMinor: 1000,
      );

      expect(outcome.errorOrNull, isA<AppFailure>());
    });

    test('U44 a wasm rule returns the sandbox total', () async {
      final engine = PromoEngine(sandbox: _EchoSandbox());

      final outcome = await engine.evaluate(
        source: 'wasm:rule',
        regionCode: 'US',
        subtotalMinor: 1000,
      );

      expect(outcome.valueOrNull?.totalMinor, 1000);
    });

    test('U44 a throwing sandbox is a typed failure', () async {
      final engine = PromoEngine(sandbox: _ThrowingSandbox());

      final outcome = await engine.evaluate(
        source: 'wasm:rule',
        regionCode: 'US',
        subtotalMinor: 1000,
      );

      expect(outcome.errorOrNull?.message, contains('sandbox threw'));
    });
  });
}
