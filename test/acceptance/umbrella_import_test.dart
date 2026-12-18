@Tags(['acceptance'])
library;

import 'package:flutter_test/flutter_test.dart';
// Only the root barrel is imported for the surface under test (the graph
// helper is test support, not a surface import).
import 'package:zuraffa_commerce/zuraffa_commerce.dart';

import '../support/acceptance.dart';
import '../support/package_graph.dart';

void main() {
  acceptanceTest(
    'the root barrel reaches every bundled group with no other import',
    () {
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

      // Manifest guard, not an export proof: a declared dependency is always
      // resolved (see support/package_graph.dart). The type references above
      // are what prove the export - they fail to compile without it.
      expect(
        resolvedPackageNames(),
        containsAll(<String>[
          'zuraffa_core',
          'zuraffa_flutter',
          'zuraffa_auth',
          'zuraffa_agent',
          'zuraffa_wasm',
        ]),
      );
      expect(surface, isNotEmpty);
    },
  );
}
