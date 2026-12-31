import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_wasm/zuraffa_wasm.dart';

import 'package:zuraffa_commerce_example/src/application/pricing/wasm_rule_sandbox.dart';

/// A fake [ZuraffaWasmPlatform] that lets a test steer `compile`/`invoke`
/// outcomes, so the sandbox's defensive branches (compile failure, wrong
/// return arity, non-i64 return, non-round-tripping total) are exercised
/// deterministically instead of needing a crafted real module.
class _FakeWasmPlatform extends IsolateWasmPlatform {
  _FakeWasmPlatform(this._onCompile, this._onInvoke);

  final Future<Result<CompiledWasmModule, AppFailure>> Function(
    String id,
    Uint8List bytes,
    ZfaContext context,
  )
  _onCompile;
  final Future<Result<List<WasmValue>, AppFailure>> Function(
    String id,
    String export,
    List<WasmValue> args,
    ZfaContext context,
  )
  _onInvoke;

  @override
  Future<Result<CompiledWasmModule, AppFailure>> compile({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) => _onCompile(id, bytes, context);

  @override
  Future<Result<List<WasmValue>, AppFailure>> invoke({
    required String id,
    required String export,
    List<WasmValue> args = const <WasmValue>[],
    required ZfaContext context,
  }) => _onInvoke(id, export, args, context);
}

Future<Result<CompiledWasmModule, AppFailure>> _okCompile(
  String id,
  Uint8List bytes,
  ZfaContext context,
) async => Ok(CompiledWasmModule(id: id, byteLength: bytes.lengthInBytes));

void main() {
  // Valid base64url that decodes; the fake platform never validates wasm.
  const script = 'AGFzbQE=';
  late WasmRuleSandbox sandbox;

  Future<void> install({
    Future<Result<CompiledWasmModule, AppFailure>> Function(
      String,
      Uint8List,
      ZfaContext,
    )?
    compile,
    Future<Result<List<WasmValue>, AppFailure>> Function(
      String,
      String,
      List<WasmValue>,
      ZfaContext,
    )?
    invoke,
  }) async {
    ZuraffaWasmPlatform.instance = _FakeWasmPlatform(
      compile ?? _okCompile,
      invoke ??
          (
            String id,
            String export,
            List<WasmValue> args,
            ZfaContext context,
          ) async => Ok(<WasmValue>[WasmI64(BigInt.from(1000))]),
    );
    // The sandbox captures ZuraffaWasmPlatform.instance at construction, so it
    // must be installed before the sandbox is built.
    sandbox = WasmRuleSandbox();
    addTearDown(ZuraffaWasmPlatform.resetForTesting);
  }

  group(
    'WasmRuleSandbox defensive branches (fake platform, issue #176 coverage)',
    () {
      test(
        'a compile error (not already_compiled) is a typed failure',
        () async {
          await install(
            compile: (id, bytes, context) async => Err(
              AppFailure.boundaryViolation(
                message: 'fake compile boom',
                violations: const <FieldViolation>[],
              ),
            ),
          );
          final outcome = await sandbox.evaluate(
            'wasm:$script',
            const <String, int>{'subtotalMinor': 1000},
          );
          expect(outcome.isErr, isTrue);
          expect(outcome.errorOrNull?.message, contains('fake compile boom'));
        },
      );

      test(
        'a compute call returning the wrong value count fails closed',
        () async {
          await install(
            invoke: (id, export, args, context) async =>
                Ok(<WasmValue>[WasmI64(BigInt.one), WasmI64(BigInt.two)]),
          );
          final outcome = await sandbox.evaluate(
            'wasm:$script',
            const <String, int>{'subtotalMinor': 1000},
          );
          expect(outcome.isErr, isTrue);
          expect(outcome.errorOrNull?.message, contains('expected 1'));
        },
      );

      test('a compute call returning a non-i64 value fails closed', () async {
        await install(
          invoke: (id, export, args, context) async =>
              Ok(<WasmValue>[WasmF64(1.5)]),
        );
        final outcome = await sandbox.evaluate(
          'wasm:$script',
          const <String, int>{'subtotalMinor': 1000},
        );
        expect(outcome.isErr, isTrue);
        expect(outcome.errorOrNull?.message, contains('instead of i64'));
      });

      test(
        'a total that does not round-trip through int fails closed',
        () async {
          await install(
            invoke: (id, export, args, context) async =>
                Ok(<WasmValue>[WasmI64(BigInt.one << 70)]),
          );
          final outcome = await sandbox.evaluate(
            'wasm:$script',
            const <String, int>{'subtotalMinor': 1000},
          );
          expect(outcome.isErr, isTrue);
          expect(
            outcome.errorOrNull?.message,
            contains('does not fit in an int'),
          );
        },
      );
    },
  );
}
