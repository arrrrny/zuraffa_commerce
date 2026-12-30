import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/native.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_intake_service.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_service.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/ocr/tesseract_ocr_engine.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/ocr/zuraffa_ocr_engine.dart';

/// A controllable [TesseractPort]: answers a fixed text, no native binary.
final class _FakeTesseractPort implements TesseractPort {
  _FakeTesseractPort(this.text);

  final String text;
  int recognizeCalls = 0;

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
  }) async => Ok<TesseractModel, AppFailure>(
    TesseractModel(id: id, byteLength: bytes.length),
  );

  @override
  Future<Result<TesseractText, AppFailure>> recognize({
    required String modelId,
    required TesseractRequest request,
    required ZfaContext context,
  }) async {
    recognizeCalls++;
    return Ok<TesseractText, AppFailure>(TesseractText(text));
  }

  @override
  Future<Result<void, AppFailure>> unloadModel({
    required String id,
    required ZfaContext context,
  }) async => const Result.ok(null);

  @override
  Future<void> dispose() async {}
}

/// A controllable [OcrPort] for the zuraffa_ocr adapter branch.
final class _FakeOcrPort implements OcrPort {
  _FakeOcrPort(this.text);

  final String text;

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async =>
      const Result.ok(true);

  @override
  Future<Result<OcrResult, AppFailure>> recognize(
    OcrRequest request,
    ZfaContext context,
  ) async => Ok<OcrResult, AppFailure>(OcrResult(text: text, blocks: const []));

  @override
  Future<void> dispose() async {}
}

/// An [OcrEnginePort] that always fails, for the fail-closed path.
final class _BrokenOcr implements OcrEnginePort {
  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async =>
      Err<String, AppFailure>(AppFailure.unexpected(message: 'engine down'));
}

/// A plain fixture engine (no OCR) returning fixed text.
final class _FakeOcrEngine implements OcrEnginePort {
  _FakeOcrEngine(this.text);

  final String text;

  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async =>
      Ok<String, AppFailure>(text);
}

/// A recording [ZfaComputePool]: proves the intake routes its synchronous
/// parse+map stage through the pool seam (the off-UI-isolate boundary).
final class _RecordingPool implements ZfaComputePool {
  int runs = 0;

  @override
  Future<Result<O, AppFailure>> run<I, O>(
    I input,
    O Function(I) work, {
    ZfaContext? context,
  }) async {
    runs++;
    return Ok<O, AppFailure>(work(input));
  }
}

/// A pool that refuses to run, proving fail-closed behavior.
final class _BrokenPool implements ZfaComputePool {
  @override
  Future<Result<O, AppFailure>> run<I, O>(
    I input,
    O Function(I) work, {
    ZfaContext? context,
  }) async => Err<O, AppFailure>(
    AppFailure.boundaryViolation(
      message: 'pool down',
      code: 'pool_unavailable',
      violations: const <FieldViolation>[],
    ),
  );
}

void main() {
  final ctx = ZfaContext.root();

  group('ScanIntakeService', () {
    ScanIntakeService intakeFor({
      required OcrEnginePort engine,
      ZfaComputePool? pool,
      String? Function(String sku)? catalogBySku,
    }) {
      return ScanIntakeService(
        engine: engine,
        pool: pool ?? _RecordingPool(),
        catalogBySku: catalogBySku ?? (_) => null,
      );
    }

    test('a barcode fixture through the tesseract adapter yields a ScanBarcodeIntent', () async {
      final port = _FakeTesseractPort('SKU-1');
      final intake = intakeFor(
        engine: TesseractOcrEngine(
          port: port,
          modelBytes: Uint8List.fromList([1]),
        ),
        catalogBySku: (sku) => sku == 'SKU-1' ? 'Trail Runner' : null,
      );

      final result = await intake.intake(
        'barcode',
        <int>[1],
        ctx,
        orderId: 'order-9',
      );

      expect(result.isOk, isTrue);
      final targets = result.valueOrNull!;
      expect(targets.scan.parsedSku, 'SKU-1');
      expect(targets.barcodeIntent?.sku, 'SKU-1');
      expect(targets.barcodeIntent?.scanResultId, targets.scan.scanResultId);
      expect(targets.claimDraft, isNull);
      expect(targets.resolvedProductTitle, 'Trail Runner');
    });

    test(
      'a receipt fixture through the zuraffa_ocr adapter yields a claim draft',
      () async {
        final intake = intakeFor(
          engine: ZuraffaAocrEngine(
            port: _FakeOcrPort('ACME STORE\nTOTAL 129.99'),
          ),
        );

        final result = await intake.intake(
          'receipt',
          <int>[1],
          ctx,
          orderId: 'order-10',
        );

        expect(result.isOk, isTrue);
        final targets = result.valueOrNull!;
        expect(targets.scan.parsedTotalMinor, 12999);
        expect(targets.barcodeIntent, isNull);
        expect(targets.claimDraft, isNotNull);
        expect(targets.claimDraft!.orderId, 'order-10');
        expect(targets.claimDraft!.reason, contains('12999'));
      },
    );

    test(
      'a gift-card fixture through the fixture engine yields a claim draft',
      () async {
        final intake = intakeFor(
          engine: _FakeOcrEngine('GIFT CARD\nCODE: GIFT-ABC123'),
        );

        final result = await intake.intake(
          'giftCard',
          <int>[1],
          ctx,
          orderId: 'order-11',
        );

        expect(result.isOk, isTrue);
        final targets = result.valueOrNull!;
        expect(targets.scan.parsedGiftCode, 'GIFT-ABC123');
        expect(targets.claimDraft, isNotNull);
        expect(targets.claimDraft!.reason, contains('GIFT-ABC123'));
      },
    );

    test(
      'without an orderId a barcode still maps but no claim is drafted',
      () async {
        final intake = intakeFor(engine: _FakeOcrEngine('SKU-1'));

        final result = await intake.intake('barcode', <int>[1], ctx);

        expect(result.isOk, isTrue);
        final targets = result.valueOrNull!;
        expect(targets.barcodeIntent, isNotNull);
        expect(targets.claimDraft, isNull);
      },
    );

    test(
      'the synchronous parse+map runs through the compute pool seam',
      () async {
        final pool = _RecordingPool();
        final intake = intakeFor(
          engine: _FakeOcrEngine('TOTAL 129.99'),
          pool: pool,
        );

        await intake.intake('receipt', <int>[1], ctx, orderId: 'order-12');

        expect(pool.runs, greaterThan(0));
      },
    );

    test('a pool refusal fails closed with a typed AppFailure', () async {
      final intake = intakeFor(
        engine: _FakeOcrEngine('TOTAL 129.99'),
        pool: _BrokenPool(),
      );

      final result = await intake.intake(
        'receipt',
        <int>[1],
        ctx,
        orderId: 'order-13',
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'pool_unavailable');
    });

    test('an engine failure is a typed failure and never throws', () async {
      final intake = intakeFor(engine: _BrokenOcr());

      final result = await intake.intake(
        'receipt',
        <int>[1],
        ctx,
        orderId: 'order-14',
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppFailure>());
    });
  });
}
