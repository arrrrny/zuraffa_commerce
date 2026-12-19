import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_service.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

final class _FixtureOcr implements OcrEnginePort {
  _FixtureOcr(this.text);

  final String text;

  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async =>
      Ok<String, AppFailure>(text);
}

final class _BrokenOcr implements OcrEnginePort {
  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async =>
      Err<String, AppFailure>(AppFailure.unexpected(message: 'engine crashed'));
}

void main() {
  final ctx = ZfaContext.root();
  ScanService serviceWith(String text) => ScanService(
    engine: _FixtureOcr(text),
    catalogBySku: (sku) => sku == 'SKU-1' ? 'Trail Runner' : null,
  );

  group('scan service', () {
    test('U21 a receipt fixture parses its total', () async {
      final result = await serviceWith('ACME STORE\nTOTAL 129.99\nTHANK YOU')
          .scan('receipt', <int>[1], ctx);

      expect(result.valueOrNull?.scan.parsedTotalMinor, 12999);
    });

    test('U22 a gift-card fixture parses its code', () async {
      final result = await serviceWith('GIFT CARD\nCODE: GIFT-ABC123')
          .scan('giftCard', <int>[1], ctx);

      expect(result.valueOrNull?.scan.parsedGiftCode, 'GIFT-ABC123');
    });

    test('U23 a barcode fixture parses its SKU', () async {
      final result = await serviceWith('SKU-1').scan('barcode', <int>[1], ctx);

      expect(result.valueOrNull?.scan.parsedSku, 'SKU-1');
    });

    test('U24 a known SKU resolves to the catalog product', () async {
      final result = await serviceWith('SKU-1').scan('barcode', <int>[1], ctx);

      expect(result.valueOrNull?.resolvedProductTitle, 'Trail Runner');
    });

    test(
      'U25 an unreadable fixture is a typed failure naming the scan kind',
      () async {
        final broken = ScanService(
          engine: _BrokenOcr(),
          catalogBySku: (_) => null,
        );

        final result = await broken.scan('receipt', <int>[1], ctx);

        expect(result.errorOrNull, isA<AppFailure>());
        expect(result.errorOrNull?.message, contains('receipt'));
      },
    );

    test('U21b a thousands separator parses the full total', () async {
      final result = await serviceWith('ACME STORE\nTOTAL 1,234.56\nTHANK YOU')
          .scan('receipt', <int>[1], ctx);

      expect(result.valueOrNull?.scan.parsedTotalMinor, 123456);
    });

    test('U21c a comma decimal still parses', () async {
      final result = await serviceWith('TOTAL 129,99')
          .scan('receipt', <int>[1], ctx);

      expect(result.valueOrNull?.scan.parsedTotalMinor, 12999);
    });

    test('U22b a gift-card code parses case-insensitively', () async {
      final result = await serviceWith('gift card\ncode: gift-abc123')
          .scan('giftCard', <int>[1], ctx);

      expect(result.valueOrNull?.scan.parsedGiftCode, 'gift-abc123');
    });

    test('U22c scan ids do not collide across instances', () async {
      final first = await serviceWith('SKU-1').scan('barcode', <int>[1], ctx);
      final second = await serviceWith('SKU-1').scan('barcode', <int>[1], ctx);

      expect(
        first.valueOrNull?.scan.scanResultId,
        isNot(second.valueOrNull?.scan.scanResultId),
      );
    });

    test('U44 a scan emits a span carrying its kind and status', () async {
      final telemetry = Telemetry();
      final service = ScanService(
        engine: _FixtureOcr('SKU-1'),
        catalogBySku: (_) => null,
        telemetry: telemetry,
      );

      await service.scan('barcode', <int>[1], ctx);

      final span = telemetry.spans.single;
      expect(span.name, 'scan.scan');
      expect(span.status, 'ok');
      expect(span.attributes['scan.kind'], 'barcode');
    });

    test('U44 a failed scan ends its span error', () async {
      final telemetry = Telemetry();
      final service = ScanService(
        engine: _BrokenOcr(),
        catalogBySku: (_) => null,
        telemetry: telemetry,
      );

      await service.scan('receipt', <int>[1], ctx);

      expect(telemetry.spans.single.status, 'error');
    });

    test('U44 localized amounts parse every separator shape', () async {
      final both = await serviceWith('TOTAL 1.234,56')
          .scan('receipt', <int>[1], ctx);
      final commaOnly = await serviceWith('TOTAL 12,345')
          .scan('receipt', <int>[1], ctx);
      final dotOnly = await serviceWith('TOTAL 1.234')
          .scan('receipt', <int>[1], ctx);

      expect(both.valueOrNull?.scan.parsedTotalMinor, 123456);
      expect(commaOnly.valueOrNull?.scan.parsedTotalMinor, 1234500);
      expect(dotOnly.valueOrNull?.scan.parsedTotalMinor, 123400);
    });

    test('U44 a gift code without the CODE prefix parses', () async {
      final result = await serviceWith('GIFT-ABC123')
          .scan('giftCard', <int>[1], ctx);

      expect(result.valueOrNull?.scan.parsedGiftCode, 'GIFT-ABC123');
    });
  });
}
