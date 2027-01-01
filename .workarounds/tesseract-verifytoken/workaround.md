# Workaround: `_FakeTesseractPort` missing `TesseractPort.verifyToken`

- **Why (misfire + root cause):** PR #147 CI (`ci/analyze`, run 52232417968) failed to compile
  `example/test/infrastructure/ocr/tesseract_ocr_engine_test.dart` with
  `Missing concrete implementation of 'TesseractPort.verifyToken'
  (non_abstract_class_inherits_abstract_member)`. The example pins
  `zuraffa_tesseract ^8.0.0-dev.63` and `zuraffa_core ^8.0.0-dev.58`; the resolved
  `ZfaPlatformPort` (zuraffa_core) declares `verifyToken`, so any class implementing
  `TesseractPort` must implement it, but the test's `_FakeTesseractPort` omits it.
- **What (exact files/lines/symbols changed):**
  `example/test/infrastructure/ocr/tesseract_ocr_engine_test.dart` — added
  `@override String verifyToken() => 'tesseract';` to `_FakeTesseractPort` (canned token;
  no test dispatches on it).
- **Opened GitHub issue:** https://github.com/arrrrny/zuraffa_commerce/issues/162
- **Proper implementation plan:** The commerce-side fake now satisfies the resolved zuraffa
  interface, which unblocks CI. If the intended fix is upstream — `TesseractPort` providing a
  default `verifyToken`, or aligning the example/tesseract/core pins — address it in
  `arrrrny/zuraffa`; then this override can be removed or simplified.
- **Exit criteria:** CI `ci/analyze` green and the example test file compiles/passes (verified
  locally via `flutter test` + `dart analyze`). Re-check/remove the override if zuraffa later
  makes `verifyToken` concrete/default in `TesseractPort`.