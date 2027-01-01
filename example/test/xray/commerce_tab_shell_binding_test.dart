import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

import '../support/pump_app.dart';

/// Covers the `CommerceTabShellState._bindProbe` AddToCart xray binding
/// (commerce_tab_shell_state.dart:251-261) — issue #176 coverage.
///
/// Booting the shell runs `_bindProbe`, which installs the `AddToCart`
/// binding (decode `AddToCartIntent.fromWire` + dispatch the use case) into
/// the xray seam; dispatching a valid wire through it executes the closure
/// bodies.
void main() {
  testWidgets(
    'the shell boots an AddToCart xray binding that decodes and dispatches '
    '(issue #176 coverage)',
    (tester) async {
      await pumpExampleApp(tester);

      final wire = AddToCartIntentMockData.single().toWire();
      final seed = jsonEncode(<String, Object?>{
        'store': 'Cart',
        'records': <Map<String, Object?>>[
          <String, Object?>{
            'cartId': 'cartid-0',
            'tenantId': 'shopper',
            'marketCode': 'US',
            'locked': false,
          },
        ],
      });
      zfaXraySeedStoreJson(seed);
      final response = jsonEncode(<String, Object?>{
        'intent': 'AddToCart',
        'arguments': wire,
      });
      final decoded = jsonDecode(
        zfaXrayDispatchIntentJson(response),
      ) as Map<String, Object?>;

      expect(decoded['intent'], 'AddToCart');
      expect(
        decoded['accepted'],
        isNot(false),
        reason: 'AddToCart binding missing or wire rejected: $decoded',
      );
    },
  );
}
