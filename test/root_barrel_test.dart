import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// The root barrel is the umbrella's front door: it must re-export exactly the
/// six domain sub-barrels, no more and no fewer.
void main() {
  test('the root barrel exports exactly the six sub-barrels', () {
    final barrel = File('lib/zuraffa_commerce.dart');
    expect(barrel.existsSync(), isTrue, reason: 'root barrel must exist');

    // Accepts `export 'x.dart';` and `export 'x.dart' hide A, B;` (any
    // whitespace) - the conflict-resolution clauses are part of the contract.
    final exports = RegExp(r"export '([^']+)'(?:\s+(?:hide|show)\s[^;]+)?;")
        .allMatches(barrel.readAsStringSync())
        .map((match) => match.group(1))
        .toList();

    expect(exports, <String>[
      'commerce.dart',
      'ui.dart',
      'plugins.dart',
      'ai.dart',
      'native.dart',
      'testing.dart',
    ]);
  });
}
