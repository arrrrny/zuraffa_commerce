import 'dart:convert';
import 'dart:typed_data';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_service.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

/// OCR engine backed by [zuraffa_tesseract].
///
/// The [TesseractPort] is injected, so headless CI exercises this class on a
/// fake port — no native Tesseract binary or traineddata is required. The
/// image bytes travel to the port as a `data:` URL, which
/// [TesseractRequest.image] documents as resolvable by any adapter. A raw
/// exception never crosses the boundary: failures are [Result]s, and unexpected
/// throws are typed [AppFailure.boundaryViolation]s.
final class TesseractOcrEngine implements OcrEnginePort {
  TesseractOcrEngine({
    required this.port,
    required this.modelBytes,
    this.modelId = 'eng',
    this.language = 'eng',
    ZfaContext? context,
  }) : _context = context ?? ZfaContext.root();

  final TesseractPort port;
  final Uint8List modelBytes;
  final String modelId;

  /// The language handed to the engine (e.g. `eng`, `eng+deu`).
  final String language;
  final ZfaContext _context;

  TesseractService? _service;

  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async {
    switch (await _serviceOrLoad()) {
      case Err(:final failure):
        return Err<String, AppFailure>(failure);
      case Ok(:final value):
        return _recognize(value, image);
    }
  }

  Future<Result<TesseractService, AppFailure>> _serviceOrLoad() async {
    final cached = _service;
    if (cached != null) return Ok<TesseractService, AppFailure>(cached);
    try {
      final service = TesseractService(port: port);
      final loaded = await service.loadModel(
        id: modelId,
        bytes: modelBytes,
        context: _context,
      );
      if (loaded case Err(:final failure)) {
        return Err<TesseractService, AppFailure>(failure);
      }
      _service = service;
      return Ok<TesseractService, AppFailure>(service);
    } on AppFailure catch (failure) {
      return Err<TesseractService, AppFailure>(failure);
    } on Exception catch (error) {
      return Err<TesseractService, AppFailure>(
        AppFailure.boundaryViolation(
          message: 'Tesseract model load failed: $error',
          code: 'ocr_engine_load_failed',
          violations: const <FieldViolation>[],
        ),
      );
    }
  }

  Future<Result<String, AppFailure>> _recognize(
    TesseractService service,
    List<int> image,
  ) async {
    try {
      final result = await service.recognize(
        modelId: modelId,
        request: TesseractRequest(image: _dataUrl(image), language: language),
        context: _context,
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
          message: 'Tesseract recognition failed: $error',
          code: 'ocr_engine_recognize_failed',
          violations: const <FieldViolation>[],
        ),
      );
    }
  }

  String _dataUrl(List<int> image) =>
      'data:image/png;base64,${base64Encode(image)}';
}
