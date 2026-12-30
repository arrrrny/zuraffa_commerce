import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_service.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/ocr/tesseract_ocr_engine.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/ocr/zuraffa_ocr_engine.dart';
import 'package:zuraffa_ocr/zuraffa_ocr.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

/// A controllable [TesseractPort]: records calls, then answers queued results
/// or throws. No native Tesseract binary or traineddata is required.
final class _FakeTesseractPort implements TesseractPort {
  _FakeTesseractPort({
    this.loadResult,
    this.recognizeResult,
    this.loadThrows,
    this.recognizeThrows,
  });

  final Result<TesseractModel, AppFailure>? loadResult;
  final Result<TesseractText, AppFailure>? recognizeResult;
  final Object? loadThrows;
  final Object? recognizeThrows;

  int loadCalls = 0;
  int recognizeCalls = 0;
  String? lastModelId;
  String? lastImage;

  @override
  String verifyToken() => tesseractPlatformContractToken;

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async =>
      const Result.ok(true);

  @override
  Future<Result<TesseractModel, AppFailure>> loadModel({
    required String id,
    required Uint8List bytes,
    required ZfaContext context,
  }) async {
    loadCalls++;
    lastModelId = id;
    if (loadThrows != null) throw loadThrows!;
    return loadResult ??
        Ok<TesseractModel, AppFailure>(
          TesseractModel(id: id, byteLength: bytes.length),
        );
  }

  @override
  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  }) async {
    recognizeCalls++;
    lastModelId = modelId;
    lastImage = request.image;
    if (recognizeThrows != null) throw recognizeThrows!;
    return recognizeResult ??
        Ok<TesseractText, AppFailure>(
          const TesseractText('ACME STORE\nTOTAL 129.99'),
        );
  }

  @override
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async => const Result.ok(null);

  @override
  Future<void> dispose() async {}

  // TesseractPort.verifyToken — required by the platform port contract under
  // the resolved zuraffa_core; the fake answers with a canned token (no test
  // dispatches on it).
  // WORKAROUND(tesseract-verifytoken): https://github.com/arrrrny/zuraffa_commerce/issues/162 — .workarounds/tesseract-verifytoken/workaround.md
  @override
  String verifyToken() => 'tesseract';
}

/// A controllable [OcrPort] for the zuraffa_ocr selector branch.
final class _FakeOcrPort implements OcrPort {
  _FakeOcrPort(this.text, {this.recognizeResult, this.recognizeThrows});

  final String text;
  final Result<OcrResult, AppFailure>? recognizeResult;
  final Object? recognizeThrows;

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async =>
      const Result.ok(true);

  @override
  Future<Result<OcrResult, AppFailure>> recognize(
    OcrRequest request,
    ZfaContext context,
  ) async {
    if (recognizeResult != null) return recognizeResult!;
    if (recognizeThrows != null) throw recognizeThrows!;
    return Ok<OcrResult, AppFailure>(OcrResult(text: text, blocks: const []));
  }

  @override
  Future<void> dispose() async {}
}

void main() {
  final modelBytes = Uint8List.fromList([1, 2, 3]);

  group('TesseractOcrEngine', () {
    test('happy path returns the OCR text and drives the port once', () async {
      final port = _FakeTesseractPort();
      final engine = TesseractOcrEngine(port: port, modelBytes: modelBytes);

      final result = await engine.extractText(Uint8List.fromList([9, 9]));

      expect(result.valueOrNull, 'ACME STORE\nTOTAL 129.99');
      expect(port.loadCalls, 1);
      expect(port.recognizeCalls, 1);
      expect(port.lastModelId, 'eng');
      expect(port.lastImage, startsWith('data:image/png;base64,'));
    });

    test('empty OCR text is Ok with the empty string', () async {
      final engine = TesseractOcrEngine(
        port: _FakeTesseractPort(
          recognizeResult: Ok<TesseractText, AppFailure>(
            const TesseractText(''),
          ),
        ),
        modelBytes: modelBytes,
      );

      final result = await engine.extractText(Uint8List.fromList([1]));

      expect(result.valueOrNull, '');
      expect(result.isOk, isTrue);
    });

    test('a typed load failure surfaces as Err, not an exception', () async {
      final failure = AppFailure.notFound(
        message: 'traineddata missing',
        code: 'no_tessdata',
      );
      final engine = TesseractOcrEngine(
        port: _FakeTesseractPort(
          loadResult: Err<TesseractModel, AppFailure>(failure),
        ),
        modelBytes: modelBytes,
      );

      final result = await engine.extractText(Uint8List.fromList([1]));

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, same(failure));
    });

    test(
      'a typed recognize failure surfaces as Err, not an exception',
      () async {
        final failure = AppFailure.timeout(
          message: 'recognition timed out',
          code: 'ocr_timeout',
        );
        final engine = TesseractOcrEngine(
          port: _FakeTesseractPort(
            recognizeResult: Err<TesseractText, AppFailure>(failure),
          ),
          modelBytes: modelBytes,
        );

        final result = await engine.extractText(Uint8List.fromList([1]));

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, same(failure));
      },
    );

    test('an unexpected throw while loading is a boundaryViolation', () async {
      final engine = TesseractOcrEngine(
        port: _FakeTesseractPort(loadThrows: Exception('load boom')),
        modelBytes: modelBytes,
      );

      final result = await engine.extractText(Uint8List.fromList([1]));

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'ocr_engine_load_failed');
    });

    test(
      'an unexpected throw while recognizing is a boundaryViolation',
      () async {
        final engine = TesseractOcrEngine(
          port: _FakeTesseractPort(
            recognizeThrows: Exception('recognize boom'),
          ),
          modelBytes: modelBytes,
        );

        final result = await engine.extractText(Uint8List.fromList([1]));

        expect(result.isErr, isTrue);
        expect(result.errorOrNull?.code, 'ocr_engine_recognize_failed');
      },
    );

    test('an AppFailure thrown by the port is passed through as Err', () async {
      final failure = AppFailure.unexpected(message: 'port exploded');
      final engine = TesseractOcrEngine(
        port: _FakeTesseractPort(recognizeThrows: failure),
        modelBytes: modelBytes,
      );

      final result = await engine.extractText(Uint8List.fromList([1]));

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, same(failure));
    });

    test(
      'an AppFailure thrown while loading is passed through as Err',
      () async {
        final failure = AppFailure.policyDenied(
          message: 'model denied',
          code: 'model_denied',
        );
        final engine = TesseractOcrEngine(
          port: _FakeTesseractPort(loadThrows: failure),
          modelBytes: modelBytes,
        );

        final result = await engine.extractText(Uint8List.fromList([1]));

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, same(failure));
      },
    );

    test('the model is loaded once and reused across scans', () async {
      final port = _FakeTesseractPort();
      final engine = TesseractOcrEngine(port: port, modelBytes: modelBytes);

      await engine.extractText(Uint8List.fromList([1]));
      await engine.extractText(Uint8List.fromList([2]));

      expect(port.loadCalls, 1);
      expect(port.recognizeCalls, 2);
    });
  });

  group('createOcrEngine selector', () {
    test('fixture returns a canned-text engine', () async {
      final engine = createOcrEngine(
        OcrEngineKind.fixture,
        fixtureText: 'FIXTURE TEXT',
      );

      final result = await engine.extractText(Uint8List.fromList([1]));

      expect(result.valueOrNull, 'FIXTURE TEXT');
    });

    test('zuraffaTesseract builds a TesseractOcrEngine that runs', () async {
      final engine = createOcrEngine(
        OcrEngineKind.zuraffaTesseract,
        tesseractPort: _FakeTesseractPort(),
        tesseractModelBytes: modelBytes,
      );

      expect(engine, isA<TesseractOcrEngine>());
      final result = await engine.extractText(Uint8List.fromList([1]));
      expect(result.valueOrNull, 'ACME STORE\nTOTAL 129.99');
    });

    test('zuraffaOcr builds a ZuraffaAocrEngine that runs', () async {
      final engine = createOcrEngine(
        OcrEngineKind.zuraffaOcr,
        ocrPort: _FakeOcrPort('OCR TEXT'),
      );

      expect(engine, isA<ZuraffaAocrEngine>());
      final result = await engine.extractText(Uint8List.fromList([1]));
      expect(result.valueOrNull, 'OCR TEXT');
    });

    test('zuraffaOcr passes a typed port failure through as Err', () async {
      final failure = AppFailure.notFound(
        message: 'no adapter',
        code: 'port_not_wired',
      );
      final engine = createOcrEngine(
        OcrEngineKind.zuraffaOcr,
        ocrPort: _FakeOcrPort(
          '',
          recognizeResult: Err<OcrResult, AppFailure>(failure),
        ),
      );

      final result = await engine.extractText(Uint8List.fromList([1]));

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, same(failure));
    });

    test(
      'zuraffaOcr maps an unexpected throw to a boundaryViolation',
      () async {
        final engine = createOcrEngine(
          OcrEngineKind.zuraffaOcr,
          ocrPort: _FakeOcrPort('', recognizeThrows: Exception('ocr boom')),
        );

        final result = await engine.extractText(Uint8List.fromList([1]));

        expect(result.isErr, isTrue);
        expect(result.errorOrNull?.code, 'ocr_engine_recognize_failed');
      },
    );

    test(
      'zuraffaTesseract without an injected port is a typed failure',
      () async {
        final engine = createOcrEngine(OcrEngineKind.zuraffaTesseract);

        final result = await engine.extractText(Uint8List.fromList([1]));

        expect(result.isErr, isTrue);
        expect(result.errorOrNull?.code, 'port_not_wired');
      },
    );

    test('zuraffaOcr without an injected port is a typed failure', () async {
      final engine = createOcrEngine(OcrEngineKind.zuraffaOcr);

      final result = await engine.extractText(Uint8List.fromList([1]));

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'port_not_wired');
    });

    test('zuraffaOcr passes a thrown AppFailure through as Err', () async {
      final failure = AppFailure.unexpected(message: 'ocr port exploded');
      final engine = createOcrEngine(
        OcrEngineKind.zuraffaOcr,
        ocrPort: _FakeOcrPort('', recognizeThrows: failure),
      );

      final result = await engine.extractText(Uint8List.fromList([1]));

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, same(failure));
    });
  });
}
