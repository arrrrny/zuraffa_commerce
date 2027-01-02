import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_mapping.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/scan_result/scan_result.dart';

ScanResult _scan({
  required String scanResultId,
  required String kind,
  required String rawText,
  int? parsedTotalMinor,
  String? parsedGiftCode,
  String? parsedSku,
}) => ScanResult.fromTrusted(
  scanResultId: scanResultId,
  kind: kind,
  rawText: rawText,
  confidence: 1,
  parsedTotalMinor: parsedTotalMinor,
  parsedGiftCode: parsedGiftCode,
  parsedSku: parsedSku,
  scannedAt: DateTime.utc(2026, 12, 30),
);

void main() {
  group('ScanMapper', () {
    test('a barcode scan maps to a ScanBarcodeIntent carrying the SKU', () {
      final intent = ScanMapper.toScanBarcodeIntent(
        _scan(
          scanResultId: 'scan-1',
          kind: 'barcode',
          rawText: 'SKU-1',
          parsedSku: 'SKU-1',
        ),
      );

      expect(intent, isNotNull);
      expect(intent!.sku, 'SKU-1');
      expect(intent.scanResultId, 'scan-1');
    });

    test('a non-barcode scan maps to no barcode intent', () {
      expect(
        ScanMapper.toScanBarcodeIntent(
          _scan(
            scanResultId: 'scan-2',
            kind: 'receipt',
            rawText: 'TOTAL 129.99',
            parsedTotalMinor: 12999,
          ),
        ),
        isNull,
      );
    });

    test('a barcode scan without a SKU maps to no intent (fail closed)', () {
      expect(
        ScanMapper.toScanBarcodeIntent(
          _scan(
            scanResultId: 'scan-3',
            kind: 'barcode',
            rawText: '   ',
            parsedSku: '   ',
          ),
        ),
        isNull,
      );
    });

    test('a receipt scan maps to a ReturnClaim draft carrying the total', () {
      final claim = ScanMapper.toReturnClaimDraft(
        _scan(
          scanResultId: 'scan-4',
          kind: 'receipt',
          rawText: 'TOTAL 129.99',
          parsedTotalMinor: 12999,
        ),
        orderId: 'order-1',
      );

      expect(claim, isNotNull);
      expect(claim!.orderId, 'order-1');
      expect(claim.claimId, 'claim-scan-4');
      expect(claim.status, 'draft');
      expect(claim.reason, contains('12999'));
    });

    test('a gift-card scan maps to a ReturnClaim draft carrying the code', () {
      final claim = ScanMapper.toReturnClaimDraft(
        _scan(
          scanResultId: 'scan-5',
          kind: 'giftCard',
          rawText: 'CODE: GIFT-ABC123',
          parsedGiftCode: 'GIFT-ABC123',
        ),
        orderId: 'order-2',
      );

      expect(claim, isNotNull);
      expect(claim!.orderId, 'order-2');
      expect(claim.reason, contains('GIFT-ABC123'));
    });

    test('a scan with neither total nor gift code maps to no claim', () {
      expect(
        ScanMapper.toReturnClaimDraft(
          _scan(
            scanResultId: 'scan-6',
            kind: 'barcode',
            rawText: 'SKU-1',
            parsedSku: 'SKU-1',
          ),
          orderId: 'order-3',
        ),
        isNull,
      );
    });

    test('a non-barcode scan carrying a SKU maps to no barcode intent (fail closed by kind)', () {
      expect(
        ScanMapper.toScanBarcodeIntent(
          _scan(
            scanResultId: 'scan-7',
            kind: 'receipt',
            rawText: 'SKU-1 TOTAL 129.99',
            parsedTotalMinor: 12999,
            parsedSku: 'SKU-1',
          ),
        ),
        isNull,
      );
    });

    test('a barcode scan carrying a total maps to no return-claim draft (fail closed by kind)', () {
      expect(
        ScanMapper.toReturnClaimDraft(
          _scan(
            scanResultId: 'scan-8',
            kind: 'barcode',
            rawText: 'SKU-1',
            parsedSku: 'SKU-1',
            parsedTotalMinor: 12999,
          ),
          orderId: 'order-4',
        ),
        isNull,
      );
    });

    test(
      'the mapper is constructible (const constructor, issue #176 coverage)',
      () {
        expect(const ScanMapper(), isA<ScanMapper>());
        // A non-const instantiation executes the constructor at runtime so the
        // coverage line for the constructor is attributed (a const invocation
        // is resolved at compile time and does not execute it).
        expect(ScanMapper(), isA<ScanMapper>());
      },
    );
  });
}
