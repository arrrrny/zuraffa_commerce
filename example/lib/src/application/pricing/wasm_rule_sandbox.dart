import 'dart:convert';
import 'dart:typed_data';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_wasm/zuraffa_wasm.dart';

import 'promo_engine.dart';

/// Executes merchant rule scripts in a real sandboxed [zuraffa_wasm] module.
///
/// The [source] is the rule source the [PromoEngine] passes (`wasm:<script>`);
/// [script] is the base64url-encoded WASM module, which must export `compute`
/// with signature `(i64) -> i64` and return the total in minor units. Modules
/// are compiled once and cached; each evaluation runs on the runtime's isolate
/// under a [ZfaContext] carrying [timeout], so a non-terminating module is
/// killed at the bound and surfaces as a typed [AppFailure.timeout] — the
/// deterministic fallback. The runtime exposes no host functions, memory or
/// tables, so a module cannot reach the host, and a malformed module fails
/// closed as a typed failure.
final class WasmRuleSandbox implements RuleSandboxPort {
  WasmRuleSandbox({
    this.timeout = const Duration(seconds: 2),
    WasmService? service,
  }) : _service = service ?? WasmService(port: ZuraffaWasmPlatform.instance);

  /// The bound applied to every evaluation's [ZfaContext] deadline.
  final Duration timeout;

  /// The wasm runtime facade; injectable to test the failure and boundary
  /// branches without a native module.
  final WasmService _service;
  final Set<String> _compiled = <String>{};

  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async {
    final subtotal = inputs['subtotalMinor'];
    if (subtotal == null) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'rule sandbox: subtotalMinor is required',
          violations: const [],
        ),
      );
    }
    final script = _scriptOf(source);
    final Uint8List bytes;
    try {
      bytes = base64Url.decode(script);
    } on FormatException {
      return Err(
        AppFailure.boundaryViolation(
          message: 'rule sandbox: script is not base64url wasm',
          violations: const [],
        ),
      );
    }
    if (!_compiled.contains(script)) {
      final context = ZfaContext.root(deadline: DateTime.now().add(timeout));
      final compiled = await _service.compile(
        id: script,
        bytes: bytes,
        context: context,
      );
      if (compiled.isErr && compiled.errorOrNull?.code != 'already_compiled') {
        return Err(compiled.errorOrNull!);
      }
      _compiled.add(script);
    }
    final context = ZfaContext.root(deadline: DateTime.now().add(timeout));
    final call = await _service.call(
      config: WasmCallConfigValues.fromValues(
        moduleId: script,
        export: 'compute',
        args: <WasmValue>[WasmI64(BigInt.from(subtotal))],
      ),
      context: context,
    );
    return switch (call) {
      Err(:final failure) => Err(failure),
      Ok(:final value) when value.length != 1 => Err(
        AppFailure.boundaryViolation(
          message:
              'rule sandbox: compute returned ${value.length} '
              'values, expected 1',
          violations: const [],
        ),
      ),
      Ok(:final value) when value.single is! WasmI64 => Err(
        AppFailure.boundaryViolation(
          message:
              'rule sandbox: compute returned '
              '${value.single.runtimeType} instead of i64',
          violations: const [],
        ),
      ),
      Ok(:final value) => _total(value.single as WasmI64),
    };
  }

  /// Maps the module's i64 total to the engine's int, failing closed when the
  /// value does not round-trip through a native int.
  Result<int, AppFailure> _total(WasmI64 value) {
    final total = value.value.toInt();
    if (value.value != BigInt.from(total)) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'rule sandbox: total ${value.value} does not fit in an int',
          violations: const [],
        ),
      );
    }
    return Ok(total);
  }

  /// Strips the engine's `wasm:` prefix; a bare script is accepted too.
  static String _scriptOf(String source) =>
      source.startsWith('wasm:') ? source.substring(5) : source;
}
