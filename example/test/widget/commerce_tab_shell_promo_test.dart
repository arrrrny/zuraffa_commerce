import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';

import 'package:zuraffa_commerce_example/src/app/commerce_tab_shell.dart';
import 'package:zuraffa_commerce_example/src/app/commerce_tab_shell_state.dart';

/// The deterministic demo promo sandbox behind the studio workbench: the
/// `wasm:` arm reports a typed failure (the native runtime gap, ZC-005) and
/// any other arm passes the subtotal through. Driven directly through the
/// shell seam so both branches are covered without driving the editor.
void main() {
  testWidgets(
    'the demo promo sandbox reports wasm failures and passes other rules through',
    (tester) async {
      final key = GlobalKey<CommerceTabShellState>();
      await tester.pumpWidget(MaterialApp(home: CommerceTabShell(key: key)));
      await tester.pumpAndSettle();

      final state = key.currentState!;

      // wasm: arm -> typed failure, never a silent pass
      final wasm = await state.evaluateDemoRule('wasm:print(1)');
      switch (wasm) {
        case Err(:final failure):
          expect(failure.message, contains('native runtime'));
        case Ok():
          fail('a wasm: rule must fail closed through the demo sandbox');
      }

      // non-wasm arm -> passes the subtotal through
      final pass = await state.evaluateDemoRule('tier:10');
      switch (pass) {
        case Ok(:final value):
          expect(value, 1000);
        case Err(:final failure):
          fail('unexpected Err for a non-wasm rule: $failure');
      }
    },
  );
}