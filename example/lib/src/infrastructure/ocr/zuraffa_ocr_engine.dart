import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_service.dart';
import 'package:zuraffa_ocr/zuraffa_ocr.dart';

/// OCR engine backed by the [zuraffa_ocr] platform adapter.
///
/// The [OcrPort] is injected, so the selector's `zuraffaOcr` branch is
/// exercisable on a fake port without a platform channel. Failures are
/// [Result]s; unexpected throws are typed [AppFailure.boundaryViolation]s.
final class ZuraffaAocrEngine implements OcrEnginePort {
  ZuraffaAocrEngine({required this.port, ZfaContext? context})
    : _context = context ?? ZfaContext.root();

  final OcrPort port;
  final ZfaContext _context;

  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async {
    try {
      final result = await port.recognize(
        OcrRequest(imageBytes: image, languages: const ['eng'], fast: false),
        _context,
      );
      return switch (result) {
        Ok(:final value) => Ok<String, AppFailure>(value.text),
        Err(:final failure) => Err<String, AppFailure>(failure),
      };
    } on AppFailure catch (failure) {
      return Err<String, AppFailure>(failure);
    } on Exception catch (error) {
      return Err<String, AppFailure>(
        AppFailure.boundaryViolation(
          message: 'zuraffa_ocr recognition failed: $error',
          code: 'ocr_engine_recognize_failed',
          violations: const <FieldViolation>[],
        ),
      );
    }
  }
}
