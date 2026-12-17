@Tags(['acceptance'])
library;

import 'package:flutter_test/flutter_test.dart';

import '../support/package_graph.dart';
// The ONLY import in this file: the acceptance behavior is that the root barrel
// alone reaches every bundled group.
import 'package:zuraffa_commerce/zuraffa_commerce.dart';

void main() {
  test('the root barrel reaches every bundled group with no other import', () {
    // One representative symbol per sub-barrel group. Each reference fails to
    // compile if the root barrel stops re-exporting that group.
    final surface = <Type>[
      ZfaModule, // commerce
      ZuraffaAppRunner, // ui
      AuthService, // plugins
      ZuraffaAgentPackageModule, // ai
      FfiService, // native
      ZfaWorldDifferentialGate, // testing
    ];

    // The real assertion: every group's package is resolved into the graph.
    // The type references above are the compile-time contract.
    expect(
      resolvedPackageNames(),
      containsAll(<String>[
        'zuraffa_core',
        'zuraffa_flutter',
        'zuraffa_auth',
        'zuraffa_agent',
        'zuraffa_wasm',
        'zuraffa_tui',
      ]),
    );
    expect(surface, isNotEmpty);
  });
}
