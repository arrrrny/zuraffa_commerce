import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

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
  scan(
    String kind,
    List<int> image, {
    ZfaContext? context,
  }) => tracedResult(telemetry, 'scan.scan', () async {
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
        final String? gift = kind == 'giftCard' ? _parseGiftCode(value) : null;
        final String? sku = kind == 'barcode' ? value.trim() : null;
        final scan = ScanResult.fromTrusted(
          scanResultId: 'scan-$_instanceId-${_sequence++}',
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
  }, attributes: <String, String>{'scan.kind': kind});

  int? _parseTotalMinor(String text) {
    final match = RegExp(
      r'TOTAL\s*:?\s*[A-Z$\u20ac\u00a3\u20ba]*\s*([0-9][0-9.,]*)',
      caseSensitive: false,
    ).firstMatch(text);
    if (match == null) return null;
    return _parseAmountMinor(match.group(1)!);
  }

  /// Parses a localized amount: the rightmost separator followed by exactly
  /// two digits is the decimal one; every other separator is thousands.
  int? _parseAmountMinor(String raw) {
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

  String? _parseGiftCode(String text) {
    final match =
        RegExp(
          r'CODE\s*:\s*([A-Z0-9-]+)',
          caseSensitive: false,
        ).firstMatch(text) ??
        RegExp(r'(GIFT-[A-Z0-9]+)', caseSensitive: false).firstMatch(text);
    return match?.group(1);
  }
}
