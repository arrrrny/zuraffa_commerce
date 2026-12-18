import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';

final class _HangingSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) => Future<Result<int, AppFailure>>.delayed(
    const Duration(days: 1),
    () => const Ok(0),
  );
}

final class _RefusingSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async => Err(
    AppFailure.policyDenied(message: 'host function not allowed: fetch'),
  );
}

final class _EchoSandbox implements RuleSandboxPort {
  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async => Ok(inputs['subtotalMinor'] ?? -1);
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
      final engine = PromoEngine(
        sandbox: _HangingSandbox(),
        timeout: const Duration(milliseconds: 20),
      );

      final outcome = await engine.evaluate(
        source: 'wasm:spin',
        regionCode: 'US',
        subtotalMinor: 10000,
      );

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
  });
}
