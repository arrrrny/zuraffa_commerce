import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';
import 'package:zuraffa_commerce_example/src/application/pricing/wasm_rule_sandbox.dart';

/// Base64url-encoded WASM modules (issue 126 fixtures). Each exports
/// `compute(i64) -> i64` and returns the total in minor units; they run on the
/// real zuraffa_wasm isolate runtime through [PromoEngine] + [WasmRuleSandbox].
const _tier15 =
    'AGFzbQEAAAABBgFgAX4BfgMCAQAHCwEHY29tcHV0ZQAACg4BDAAgAELVAH5C5AB_Cw==';
const _bundle3for2 =
    'AGFzbQEAAAABBgFgAX4BfgMCAQAHCwEHY29tcHV0ZQAACgwBCgAgAEICfkIDfws=';
const _vatDe19 =
    'AGFzbQEAAAABBgFgAX4BfgMCAQAHCwEHY29tcHV0ZQAAChABDgAgAEL83AB-QpDOAH8L';
const _hang =
    'AGFzbQEAAAABBgFgAX4BfgMCAQAHCwEHY29tcHV0ZQAACg4BDAACQANADAALC0IACw==';

/// A module that must never terminate; the sandbox's deadline kills it.
String _wasm(String script) => 'wasm:$script';

PromoEngine _engine({
  required Duration sandboxTimeout,
  Duration? engineTimeout,
}) => PromoEngine(
  sandbox: WasmRuleSandbox(timeout: sandboxTimeout),
  timeout: engineTimeout ?? const Duration(seconds: 5),
);

void main() {
  group('WasmRuleSandbox golden vectors (issue 126)', () {
    test(
      'a tier-discount rule computes the discounted total in the sandbox',
      () async {
        final engine = _engine(sandboxTimeout: const Duration(seconds: 2));

        final outcome = await engine.evaluate(
          source: _wasm(_tier15),
          regionCode: 'US',
          subtotalMinor: 100000,
        );

        expect(outcome.valueOrNull?.totalMinor, 85000); // 100000 * 85 / 100
      },
    );

    test('a tier-discount rule scales to a larger subtotal', () async {
      final engine = _engine(sandboxTimeout: const Duration(seconds: 2));

      final outcome = await engine.evaluate(
        source: _wasm(_tier15),
        regionCode: 'US',
        subtotalMinor: 1000000,
      );

      expect(outcome.valueOrNull?.totalMinor, 850000); // 1000000 * 85 / 100
    });

    test(
      'a tiered bundle rule (buy 3, pay 2) computes the bundled total',
      () async {
        final engine = _engine(sandboxTimeout: const Duration(seconds: 2));

        final outcome = await engine.evaluate(
          source: _wasm(_bundle3for2),
          regionCode: 'US',
          subtotalMinor: 30000,
        );

        expect(outcome.valueOrNull?.totalMinor, 20000); // 30000 * 2 / 3
      },
    );

    test(
      'a bundle rule truncates the division the same way the engine does',
      () async {
        final engine = _engine(sandboxTimeout: const Duration(seconds: 2));

        final outcome = await engine.evaluate(
          source: _wasm(_bundle3for2),
          regionCode: 'US',
          subtotalMinor: 10001,
        );

        expect(
          outcome.valueOrNull?.totalMinor,
          6667,
        ); // 10001 * 2 / 3 truncated
      },
    );

    test('a VAT rule applies the regional rate inside the sandbox', () async {
      final engine = _engine(sandboxTimeout: const Duration(seconds: 2));

      final outcome = await engine.evaluate(
        source: _wasm(_vatDe19),
        regionCode: 'DE',
        subtotalMinor: 1000000,
      );

      expect(outcome.valueOrNull?.totalMinor, 1190000); // 1000000 * 119 / 100
    });

    test('a VAT rule is exact at a smaller subtotal', () async {
      final engine = _engine(sandboxTimeout: const Duration(seconds: 2));

      final outcome = await engine.evaluate(
        source: _wasm(_vatDe19),
        regionCode: 'DE',
        subtotalMinor: 10000,
      );

      expect(outcome.valueOrNull?.totalMinor, 11900); // 10000 * 119 / 100
    });

    test('the same vector is deterministic across repeated calls (cached '
        'module)', () async {
      final engine = _engine(sandboxTimeout: const Duration(seconds: 2));

      final first = await engine.evaluate(
        source: _wasm(_tier15),
        regionCode: 'US',
        subtotalMinor: 100000,
      );
      final second = await engine.evaluate(
        source: _wasm(_tier15),
        regionCode: 'US',
        subtotalMinor: 100000,
      );

      expect(first.valueOrNull?.totalMinor, 85000);
      expect(second.valueOrNull?.totalMinor, 85000);
    });
  });

  group('deterministic timeout / fallback (issue 126)', () {
    test('a non-terminating module is killed at the sandbox bound as a typed '
        'timeout, not the engine\'s own timeout', () async {
      final engine = _engine(
        sandboxTimeout: const Duration(milliseconds: 400),
        engineTimeout: const Duration(seconds: 5),
      );

      final outcome = await engine.evaluate(
        source: _wasm(_hang),
        regionCode: 'US',
        subtotalMinor: 100000,
      );

      expect(outcome.isErr, isTrue);
      expect(outcome.errorOrNull?.code, 'timeout');
      // The deadline-kill came from the wasm sandbox, not the engine's
      // Future.timeout (whose message would name 5000ms).
      expect(outcome.errorOrNull?.message, contains('deadline'));
      expect(outcome.errorOrNull?.message, isNot(contains('5000')));
    });
  });

  group('fail closed (issue 126)', () {
    test(
      'a malformed module is a typed failure, not a hang or a crash',
      () async {
        final engine = _engine(sandboxTimeout: const Duration(seconds: 2));
        final bad = 'wasm:${base64Url.encode(<int>[1, 2, 3, 4, 5])}';

        final outcome = await engine.evaluate(
          source: bad,
          regionCode: 'US',
          subtotalMinor: 100000,
        );

        expect(outcome.isErr, isTrue);
        expect(outcome.errorOrNull?.code, 'wasm_invalid_module');
      },
    );

    test(
      'a script that is not base64url is a typed boundary failure',
      () async {
        final sandbox = WasmRuleSandbox();

        final outcome = await sandbox.evaluate(
          'wasm:!!!not base64!!!',
          const <String, int>{'subtotalMinor': 1000},
        );

        expect(outcome.isErr, isTrue);
        expect(outcome.errorOrNull?.message, contains('base64url'));
      },
    );

    test('a missing subtotalMinor input is a typed boundary failure', () async {
      final sandbox = WasmRuleSandbox();

      final outcome = await sandbox.evaluate(
        _wasm(_tier15),
        const <String, int>{},
      );

      expect(outcome.isErr, isTrue);
      expect(outcome.errorOrNull?.message, contains('subtotalMinor'));
    });
  });
}
