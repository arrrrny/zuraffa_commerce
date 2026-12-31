import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/application/pricing/promo_engine.dart';
import 'package:zuraffa_commerce_example/src/application/pricing/wasm_rule_sandbox.dart';
import 'package:zuraffa_wasm/zuraffa_wasm.dart';
import 'package:zuraffa_wasm_platform_interface/zuraffa_wasm_platform_interface.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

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

/// A scripted [ZuraffaWasmPlatform] so the sandbox's fail-closed boundaries
/// (compile error, wrong arity, wrong return type, non-round-tripping total)
/// are reachable without crafting raw wasm binaries. Delegates to the real
/// isolate runtime unless an override is installed.
class _FakeWasmPlatform extends IsolateWasmPlatform {
  _FakeWasmPlatform({this.compileOverride, this.invokeOverride});

  final Result<CompiledWasmModule, AppFailure>? compileOverride;
  final Result<List<WasmValue>, AppFailure>? invokeOverride;

  @override
  Future<Result<CompiledWasmModule, AppFailure>> compile({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) async =>
      compileOverride ?? super.compile(id: id, bytes: bytes, context: context);

  @override
  Future<Result<List<WasmValue>, AppFailure>> invoke({
    required String id,
    required String export,
    List<WasmValue> args = const [],
    required ZfaContext context,
  }) async =>
      invokeOverride ??
      super.invoke(id: id, export: export, args: args, context: context);
}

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

  group('fail-closed boundaries via a scripted platform (issue 126)', () {
    test('a compile failure other than already_compiled is a typed failure',
        () async {
      ZuraffaWasmPlatform.instance = _FakeWasmPlatform(
        compileOverride: Err(
          AppFailure.unexpected(message: 'compile boom', code: 'compile_boom'),
        ),
      );
      addTearDown(ZuraffaWasmPlatform.resetForTesting);
      final sandbox = WasmRuleSandbox();

      final outcome = await sandbox.evaluate(
        _wasm(_tier15),
        const <String, int>{'subtotalMinor': 1000},
      );

      expect(outcome.isErr, isTrue);
      expect(outcome.errorOrNull?.code, 'compile_boom');
    });

    test('a compute returning two values is a boundary violation', () async {
      ZuraffaWasmPlatform.instance = _FakeWasmPlatform(
        invokeOverride: Ok(<WasmValue>[
          WasmI64(BigInt.from(1)),
          WasmI64(BigInt.from(2)),
        ]),
      );
      addTearDown(ZuraffaWasmPlatform.resetForTesting);
      final sandbox = WasmRuleSandbox();

      final outcome = await sandbox.evaluate(
        _wasm(_tier15),
        const <String, int>{'subtotalMinor': 1000},
      );

      expect(outcome.isErr, isTrue);
      expect(outcome.errorOrNull?.message, contains('expected 1'));
    });

    test('a compute returning a non-i64 is a boundary violation', () async {
      ZuraffaWasmPlatform.instance = _FakeWasmPlatform(
        invokeOverride: Ok(<WasmValue>[WasmF64(1.5)]),
      );
      addTearDown(ZuraffaWasmPlatform.resetForTesting);
      final sandbox = WasmRuleSandbox();

      final outcome = await sandbox.evaluate(
        _wasm(_tier15),
        const <String, int>{'subtotalMinor': 1000},
      );

      expect(outcome.isErr, isTrue);
      expect(outcome.errorOrNull?.message, contains('instead of i64'));
    });

    test('a total that does not round-trip through int is a boundary violation',
        () async {
      ZuraffaWasmPlatform.instance = _FakeWasmPlatform(
        invokeOverride: Ok(<WasmValue>[WasmI64(BigInt.from(1) << 63)]),
      );
      addTearDown(ZuraffaWasmPlatform.resetForTesting);
      final sandbox = WasmRuleSandbox();

      final outcome = await sandbox.evaluate(
        _wasm(_tier15),
        const <String, int>{'subtotalMinor': 1000},
      );

      expect(outcome.isErr, isTrue);
      expect(outcome.errorOrNull?.message, contains('does not fit in an int'));
    });
  });
}