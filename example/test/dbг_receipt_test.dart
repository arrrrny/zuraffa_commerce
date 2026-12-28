import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/scanning/scan_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

final class _E implements OcrEnginePort {
  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async =>
      Ok('ACME STORE\nTOTAL 12999');
}

void main() {
  test('dbg receipt parse', () async {
    final svc = ScanService(
      engine: _E(),
      catalogBySku: (_) => null,
    );
    final r = await svc.scan('receipt', const <int>[1, 2, 3], ZfaContext.root());
    final scan = (r as Ok).value.scan;
    print('TOTAL=${scan.parsedTotalMinor} GIFT=${scan.parsedGiftCode} SKU=${scan.parsedSku}');
  });
}
