import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_mapping.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_service.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/return_claim/return_claim.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/scan_result/scan_result.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/scan_barcode_intent/scan_barcode_intent.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

/// The mapped result of a scan: the parsed [scan], the barcode intent that
/// opens the product (`barcodeIntent`, barcode scans only), the return-claim
/// draft (`claimDraft`, receipt/gift-card scans with an [orderId] only), and
/// the resolved catalog title (`resolvedProductTitle`, barcode scans only).
typedef ScanTargets = ({
  ScanResult scan,
  ScanBarcodeIntent? barcodeIntent,
  ReturnClaim? claimDraft,
  String? resolvedProductTitle,
});

/// Input to the pooled parse+map stage: only sendable primitives, so the
/// stage runs unchanged on an isolate-backed [ZfaComputePool].
typedef _ParseMapInput = ({
  String kind,
  String rawText,
  String scanId,
  int scannedAtUs,
  String? orderId,
});

/// The pooled parse+map work: a top-level function with no captures (only the
/// sendable input record), so it is sendable and runs on [ZfaComputePool] —
/// never on the UI isolate.
(ScanResult, ScanBarcodeIntent?, ReturnClaim?) _parseAndMap(
  _ParseMapInput input,
) {
  final orderId = input.orderId;
  final scan = ScanService.parseScan(
    kind: input.kind,
    rawText: input.rawText,
    scanId: input.scanId,
    scannedAt: DateTime.fromMicrosecondsSinceEpoch(
      input.scannedAtUs,
      isUtc: true,
    ),
  );
  return (
    scan,
    ScanMapper.toScanBarcodeIntent(scan),
    orderId == null
        ? null
        : ScanMapper.toReturnClaimDraft(scan, orderId: orderId),
  );
}

/// Wires the OCR adapters to the commerce domain.
///
/// Extracts with an [OcrEnginePort] (a platform-channel port call — no
/// `dart:io`/FFI on the caller), then runs the synchronous parse+map on
/// [pool] via [ZfaComputePool] so the mapping never lands on the UI isolate,
/// and resolves the catalog title. A pool refusal or engine failure is a
/// typed [AppFailure]; nothing is fabricated on failure.
final class ScanIntakeService {
  ScanIntakeService({
    required this.engine,
    required this.pool,
    this.catalogBySku,
    DateTime Function()? clock,
    this.telemetry,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final OcrEnginePort engine;
  final ZfaComputePool pool;
  final String? Function(String sku)? catalogBySku;
  final Telemetry? telemetry;
  final DateTime Function() _clock;

  static int _sequence = 0;
  static final String _instanceId = DateTime.now().microsecondsSinceEpoch
      .toRadixString(36);

  /// Scans [image] as [kind] (`receipt` | `giftCard` | `barcode`) and maps it
  /// to [ScanTargets]. [orderId] enables the return-claim draft for
  /// receipt/gift-card scans; barcode scans need none.
  Future<Result<ScanTargets, AppFailure>> intake(
    String kind,
    List<int> image,
    ZfaContext context, {
    String? orderId,
  }) => tracedResult(telemetry, 'scan.intake', () async {
    final extracted = await engine.extractText(image);
    return switch (extracted) {
      Err(:final failure) => Err(
        AppFailure.unexpected(message: 'scan $kind failed: ${failure.message}'),
      ),
      Ok(:final value) => _parseAndMapOnPool(kind, value, context, orderId),
    };
  }, attributes: <String, String>{'scan.kind': kind});

  Future<Result<ScanTargets, AppFailure>> _parseAndMapOnPool(
    String kind,
    String rawText,
    ZfaContext context,
    String? orderId,
  ) async {
    final input = (
      kind: kind,
      rawText: rawText,
      scanId: 'scan-$_instanceId-${_sequence++}',
      scannedAtUs: _clock().microsecondsSinceEpoch,
      orderId: orderId,
    );
    final parsed = await pool
        .run<_ParseMapInput, (ScanResult, ScanBarcodeIntent?, ReturnClaim?)>(
          input,
          _parseAndMap,
          context: context,
        );
    return switch (parsed) {
      Err(:final failure) => Err(failure),
      Ok(:final value) => Ok((
        scan: value.$1,
        barcodeIntent: value.$2,
        claimDraft: value.$3,
        resolvedProductTitle: value.$1.parsedSku == null
            ? null
            : catalogBySku?.call(value.$1.parsedSku!),
      )),
    };
  }
}
