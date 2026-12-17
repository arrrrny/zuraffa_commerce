import 'package:flutter_test/flutter_test.dart';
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

    expect(surface, hasLength(4));
  });
}
