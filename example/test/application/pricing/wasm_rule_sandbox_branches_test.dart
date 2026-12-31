import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_wasm/zuraffa_wasm.dart';

import 'package:zuraffa_commerce_example/src/application/pricing/wasm_rule_sandbox.dart';

/// A fake [WasmService] that pins the compile/call results the sandbox must
/// handle: the compile-error boundary, the multi-value and non-i64 arity guards
/// and the int round-trip failure.
class _FakeWasmService implements WasmService {
  _FakeWasmService({required this.compileResult, this.callResult});

  final Result<WasmCompiledModule, AppFailure> compileResult;
  final Result<List<WasmValue>, AppFailure>? callResult;

  @override
  Future<Result<WasmCompiledModule, AppFailure>> compile({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) async => compileResult;

  @override
  Future<Result<List<WasmValue>, AppFailure>> call({
    required WasmCallConfig config,
    required ZfaContext context,
  }) async => callResult ?? Ok(<WasmValue>[WasmI64(BigInt.from(42))]);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  group('WasmRuleSandbox guard branches with an injected service', () {
    test('a non-already_compiled compile error is returned as-is', () async {
      final sandbox = WasmRuleSandbox(
        service: _FakeWasmService(
          compileResult: Err(
            AppFailure.unexpected(message: 'compile exploded'),
          ),
        ),
      );

      final outcome = await sandbox.evaluate('wasm:AQID', const <String, int>{
        'subtotalMinor': 1000,
      });

      expect(outcome.isErr, isTrue);
      expect(outcome.errorOrNull?.message, 'compile exploded');
    });

    test('a multi-value compute is a boundary failure', () async {
      final sandbox = WasmRuleSandbox(
        service: _FakeWasmService(
          compileResult: Ok(
            WasmCompiledModule.fromTrusted(id: 'm', byteLength: 3),
          ),
          callResult: Ok(<WasmValue>[
            WasmI64(BigInt.from(1)),
            WasmI64(BigInt.from(2)),
          ]),
        ),
      );

      final outcome = await sandbox.evaluate('wasm:AQID', const <String, int>{
        'subtotalMinor': 1000,
      });

      expect(outcome.isErr, isTrue);
      expect(outcome.errorOrNull?.message, contains('expected 1'));
    });

    test('a non-i64 compute result is a boundary failure', () async {
      final sandbox = WasmRuleSandbox(
        service: _FakeWasmService(
          compileResult: Ok(
            WasmCompiledModule.fromTrusted(id: 'm', byteLength: 3),
          ),
          callResult: Ok(<WasmValue>[WasmF64(1.5)]),
        ),
      );

      final outcome = await sandbox.evaluate('wasm:AQID', const <String, int>{
        'subtotalMinor': 1000,
      });

      expect(outcome.isErr, isTrue);
      expect(outcome.errorOrNull?.message, contains('instead of i64'));
    });

    test('a total that does not round-trip through int fails closed', () async {
      final sandbox = WasmRuleSandbox(
        service: _FakeWasmService(
          compileResult: Ok(
            WasmCompiledModule.fromTrusted(id: 'm', byteLength: 3),
          ),
          callResult: Ok(<WasmValue>[
            WasmI64(BigInt.parse('9999999999999999999999999')),
          ]),
        ),
      );

      final outcome = await sandbox.evaluate('wasm:AQID', const <String, int>{
        'subtotalMinor': 1000,
      });

      expect(outcome.isErr, isTrue);
      expect(outcome.errorOrNull?.message, contains('does not fit in an int'));
    });
  });
}
