import 'dart:typed_data';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/ocr/tesseract_ocr_engine.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/ocr/zuraffa_ocr_engine.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';
import 'package:zuraffa_ocr/zuraffa_ocr.dart';
import 'package:zuraffa_tesseract/zuraffa_tesseract.dart';

/// The OCR engine seam: image bytes in, extracted text out.
abstract interface class OcrEnginePort {
  Future<Result<String, AppFailure>> extractText(List<int> image);
}

/// Which OCR engine the scanner uses.
enum OcrEngineKind {
  /// Canned text — deterministic previews and UI tests, no OCR.
  fixture,

  /// The zuraffa_ocr platform adapter.
  zuraffaOcr,

  /// The Tesseract engine from zuraffa_tesseract.
  zuraffaTesseract,
}

/// Builds the [OcrEnginePort] for [kind], so the scanner UI can switch engines
/// without touching the parsing logic.
///
/// Adapters are injected so the selector stays pure Dart and headless CI can
/// exercise every branch without a native OCR binary. Missing adapters fall
/// back to typed unwired ports, so the factory is total and never throws.
OcrEnginePort createOcrEngine(
  OcrEngineKind kind, {
  OcrPort? ocrPort,
  TesseractPort? tesseractPort,
  Uint8List? tesseractModelBytes,
  String modelId = 'eng',
  String language = 'eng',
  String fixtureText = 'ACME STORE\nTOTAL 129.99',
}) {
  return switch (kind) {
    OcrEngineKind.fixture => _FixtureOcrEngine(fixtureText),
    OcrEngineKind.zuraffaOcr => ZuraffaAocrEngine(
      port: ocrPort ?? UnwiredOcrPort(),
    ),
    OcrEngineKind.zuraffaTesseract => TesseractOcrEngine(
      port: tesseractPort ?? UnwiredTesseractPort(),
      modelBytes: tesseractModelBytes ?? Uint8List(0),
      modelId: modelId,
      language: language,
    ),
  };
}

/// A fixture engine: canned text, no OCR, for previews and UI tests.
final class _FixtureOcrEngine implements OcrEnginePort {
  _FixtureOcrEngine(this.text);

  final String text;

  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async =>
      Ok<String, AppFailure>(text);
}

/// Extracts text from a scan and routes it: a receipt total to the claim
/// form, a gift-card code, or a barcode SKU to its catalog product.
final class ScanService {
  ScanService({
    required this.engine,
    required this.catalogBySku,
    DateTime Function()? clock,
    this.telemetry,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final OcrEnginePort engine;
  final String? Function(String sku) catalogBySku;
  final Telemetry? telemetry;
  final DateTime Function() _clock;
  static int _sequence = 0;

  final String _instanceId = DateTime.now().microsecondsSinceEpoch
      .toRadixString(36);

  /// Scans [image] as [kind] (`receipt` | `giftCard` | `barcode`).
  Future<Result<({ScanResult scan, String? resolvedProductTitle}), AppFailure>>
  scan(String kind, List<int> image, ZfaContext context) =>
      tracedResult(telemetry, 'scan.scan', () async {
        final extracted = await engine.extractText(image);
        switch (extracted) {
          case Err(:final failure):
            return Err(
              AppFailure.unexpected(
                message: 'scan $kind failed: ${failure.message}',
              ),
            );
          case Ok(:final value):
            return Ok(_buildScan(kind, value));
        }
      }, attributes: <String, String>{'scan.kind': kind});

  /// Parses [rawText] into a [ScanResult] for [kind] with the given [scanId]
  /// and [scannedAt]. Pure and synchronous — the stage the intake runs on its
  /// [ZfaComputePool] so it never lands on the UI isolate.
  static ScanResult parseScan({
    required String kind,
    required String rawText,
    required String scanId,
    required DateTime scannedAt,
  }) {
    final int? total = kind == 'receipt' ? _parseTotalMinor(rawText) : null;
    final String? gift = kind == 'giftCard' ? _parseGiftCode(rawText) : null;
    final String? sku = kind == 'barcode' ? rawText.trim() : null;
    return ScanResult.fromTrusted(
      scanResultId: scanId,
      kind: kind,
      rawText: rawText,
      confidence: 1,
      parsedTotalMinor: total,
      parsedGiftCode: gift,
      parsedSku: sku,
      scannedAt: scannedAt,
    );
  }

  /// Builds the scan record and resolves the catalog title for its SKU.
  ({ScanResult scan, String? resolvedProductTitle}) _buildScan(
    String kind,
    String rawText,
  ) {
    final scan = parseScan(
      kind: kind,
      rawText: rawText,
      scanId: 'scan-$_instanceId-${_sequence++}',
      scannedAt: _clock(),
    );
    return (scan: scan, resolvedProductTitle: _resolveTitle(scan));
  }

  String? _resolveTitle(ScanResult scan) =>
      scan.parsedSku == null ? null : catalogBySku(scan.parsedSku!);

  static int? _parseTotalMinor(String text) {
    final match = RegExp(
      r'TOTAL\s*:?\s*[A-Z$\u20ac\u00a3\u20ba]*\s*([0-9][0-9.,]*)',
      caseSensitive: false,
    ).firstMatch(text);
    if (match == null) return null;
    return _parseAmountMinor(match.group(1)!);
  }

  /// Parses a localized amount: the rightmost separator followed by exactly
  /// two digits is the decimal one; every other separator is thousands.
  static int? _parseAmountMinor(String raw) {
    var value = raw;
    final lastComma = value.lastIndexOf(',');
    final lastDot = value.lastIndexOf('.');
    if (lastComma >= 0 && lastDot >= 0) {
      value = lastComma > lastDot
          ? value.replaceAll('.', '').replaceAll(',', '.')
          : value.replaceAll(',', '');
    } else if (lastComma >= 0) {
      final decimals = value.length - lastComma - 1;
      value = decimals == 2
          ? '${value.substring(0, lastComma).replaceAll(',', '')}.${value.substring(lastComma + 1)}'
          : value.replaceAll(',', '');
    } else if (lastDot >= 0) {
      final decimals = value.length - lastDot - 1;
      if (decimals != 2 && decimals != 1) {
        value = value.replaceAll('.', '');
      }
    }
    final parsed = double.tryParse(value);
    return parsed == null ? null : (parsed * 100).round();
  }

  static String? _parseGiftCode(String text) {
    final match =
        RegExp(
          r'CODE\s*:\s*([A-Z0-9-]+)',
          caseSensitive: false,
        ).firstMatch(text) ??
        RegExp(r'(GIFT-[A-Z0-9]+)', caseSensitive: false).firstMatch(text);
    return match?.group(1);
  }
}
