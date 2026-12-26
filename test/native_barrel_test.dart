import 'package:flutter_test/flutter_test.dart';

import 'support/package_graph.dart';

import 'package:zuraffa_commerce/native.dart';

void main() {
  test('native.dart exports the native package group', () {
    // One entry symbol per bundled native package.
    final surface = <Type>[
      FfiService,
      HtmlToMarkdownModule,
      WasmModule,
      OcrModule,
      TesseractModule,
    ];

    // The real assertion: every bundled package is resolved into the
    // graph. The type references above are a compile-time contract -
    // a missing export fails to compile rather than at runtime.
    expect(
      resolvedPackageNames(),
      containsAll(<String>[
        'zuraffa_ffi',
        'zuraffa_html_to_markdown_ffi',
        'zuraffa_ocr',
        'zuraffa_tesseract',
        'zuraffa_wasm',
      ]),
    );
    expect(surface, isNotEmpty);
  });
}
