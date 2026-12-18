import 'package:flutter_test/flutter_test.dart';

import 'support/package_graph.dart';

import 'package:zuraffa_commerce/ai.dart';

void main() {
  test('ai.dart exports the agent package', () {
    final surface = <Type>[ZuraffaAgentPackageModule, CommerceBrowserAgentPort];

    // The real assertion: every bundled package is resolved into the
    // graph. The type references above are a compile-time contract -
    // a missing export fails to compile rather than at runtime.
    expect(resolvedPackageNames(), containsAll(<String>['zuraffa_agent']));
    expect(surface, isNotEmpty);
  });
}
