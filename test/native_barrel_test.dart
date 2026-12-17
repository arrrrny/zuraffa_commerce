import 'package:flutter_test/flutter_test.dart';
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

    expect(surface, hasLength(5));
  });
}
