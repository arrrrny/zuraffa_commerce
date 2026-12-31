import 'package:flutter_test/flutter_test.dart';

import 'package:zuraffa_commerce_example/src/app/commerce_tab_shell_state.dart';

void main() {
  test('DemoRuleSandbox returns the subtotal for a plain rule', () async {
    final sandbox = DemoRuleSandbox();

    final outcome = await sandbox.evaluate('tier:10', const <String, int>{
      'subtotalMinor': 500,
    });

    expect(outcome.valueOrNull, 500);
  });

  test('DemoRuleSandbox fails closed for a wasm rule', () async {
    final sandbox = DemoRuleSandbox();

    final outcome = await sandbox.evaluate('wasm:anything', const <String, int>{
      'subtotalMinor': 500,
    });

    expect(outcome.isErr, isTrue);
    expect(outcome.errorOrNull?.message, contains('native runtime'));
  });
}
