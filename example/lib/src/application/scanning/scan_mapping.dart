import 'package:zuraffa_commerce_example/src/domain/entities/return_claim/return_claim.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/scan_result/scan_result.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/scan_barcode_intent/scan_barcode_intent.dart';

/// Maps a parsed [ScanResult] to its commerce domain targets:
///
/// - a barcode to a [ScanBarcodeIntent] that opens the product,
/// - a receipt or gift-card scan to a [ReturnClaim] draft for [orderId].
///
/// Pure and synchronous — no FFI, no `dart:io`, no I/O — so the mapping never
/// leaks onto the UI isolate and never performs I/O itself. A scan that does
/// not apply to a target maps to `null` (fail closed; a claim is never
/// fabricated and a barcode intent is never invented from a non-barcode).
final class ScanMapper {
  const ScanMapper();

  /// The product a barcode scan opens, or `null` when the scan is not a
  /// barcode or carried no usable SKU.
  static ScanBarcodeIntent? toScanBarcodeIntent(ScanResult scan) {
    if (scan.kind != 'barcode') return null;
    final sku = scan.parsedSku?.trim();
    if (sku == null || sku.isEmpty) return null;
    return ScanBarcodeIntent(sku: sku, scanResultId: scan.scanResultId);
  }

  /// A return-claim draft for a receipt/gift-card scan, or `null` when the
  /// scan carries neither a parsed total nor a gift-card code. [orderId] is
  /// the order the scan belongs to; a claim is never drafted without it.
  static ReturnClaim? toReturnClaimDraft(
    ScanResult scan, {
    required String orderId,
  }) {
    if (scan.kind != 'receipt' && scan.kind != 'giftCard') return null;
    final total = scan.parsedTotalMinor;
    final gift = scan.parsedGiftCode?.trim();
    if (total == null && (gift == null || gift.isEmpty)) return null;
    final reason = total != null ? 'receipt total $total' : 'gift card $gift';
    return ReturnClaim.fromTrusted(
      orderId: orderId,
      claimId: 'claim-${scan.scanResultId}',
      reason: reason,
      status: 'draft',
    );
  }
}
