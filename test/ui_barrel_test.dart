import 'package:flutter_test/flutter_test.dart';

import 'support/package_graph.dart';

import 'package:zuraffa_commerce/ui.dart';

void main() {
  test('ui.dart exports the UI package group', () {
    // Representative symbols: app runner, identified UI component, markdown
    // builder and code-editor analyzer.
    final surface = <Type>[
      ZuraffaAppRunner,
      ZfaButton,
      MarkdownBuilder,
      DartPadAnalyzer,
    ];

    // The real assertion: every bundled package is resolved into the
    // graph. The type references above are a compile-time contract -
    // a missing export fails to compile rather than at runtime.
    expect(
      resolvedPackageNames(),
      containsAll(<String>[
        'zuraffa_code_editor',
        'zuraffa_flutter',
        'zuraffa_markdown',
        'zuraffa_ui',
      ]),
    );
    expect(surface, isNotEmpty);
  });
}
