import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// The OCR engine seam: image bytes in, extracted text out.
abstract interface class OcrEnginePort {
  Future<Result<String, AppFailure>> extractText(List<int> image);
}

/// Extracts text from a scan and routes it: a receipt total to the claim
/// form, a gift-card code, or a barcode SKU to its catalog product.
final class ScanService {
  ScanService({
    required this.engine,
    required this.catalogBySku,
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final OcrEnginePort engine;
  final String? Function(String sku) catalogBySku;
  final DateTime Function() _clock;
  int _next = 0;

  /// Scans [image] as [kind] (`receipt` | `giftCard` | `barcode`).
  Future<
    Result<
      ({
        ScanResult scan,
        String? resolvedProductTitle,
      }),
      AppFailure
    >
  >
  scan(String kind, List<int> image) async {
    final extracted = await engine.extractText(image);
    switch (extracted) {
      case Err(:final failure):
        return Err(
          AppFailure.unexpected(
            message: 'scan $kind failed: ${failure.message}',
          ),
        );
      case Ok(:final value):
        final int? total = kind == 'receipt' ? _parseTotalMinor(value) : null;
        final String? gift = kind == 'giftCard'
            ? _parseGiftCode(value)
            : null;
        final String? sku = kind == 'barcode' ? value.trim() : null;
        final scan = ScanResult.fromTrusted(
          scanResultId: 'scan-${_next++}',
          kind: kind,
          rawText: value,
          confidence: 1,
          parsedTotalMinor: total,
          parsedGiftCode: gift,
          parsedSku: sku,
          scannedAt: _clock(),
        );
        return Ok((
          scan: scan,
          resolvedProductTitle: sku == null ? null : catalogBySku(sku),
        ));
    }
  }

  int? _parseTotalMinor(String text) {
    final match = RegExp(
      r'TOTAL\s*:?\s*[A-Z$\u20ac\u00a3\u20ba]*\s*([0-9]+(?:[.,][0-9]{2})?)',
      caseSensitive: false,
    ).firstMatch(text);
    if (match == null) return null;
    final raw = match.group(1)!.replaceAll(',', '.');
    return (double.parse(raw) * 100).round();
  }

  String? _parseGiftCode(String text) {
    final match =
        RegExp(r'CODE\s*:\s*([A-Z0-9-]+)').firstMatch(text) ??
        RegExp(r'(GIFT-[A-Z0-9]+)').firstMatch(text);
    return match?.group(1);
  }
}
