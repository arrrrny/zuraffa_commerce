import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

void main() {
  test('A20 a diagnostic export redacts the email but keeps order ids and '
      'SKUs', () {
    final telemetry = Telemetry(clock: () => DateTime.utc(2026, 12, 18));
    telemetry.span('checkout')
      ..setAttribute('email', 'ada@example.com')
      ..setAttribute('customerName', 'Ada Lovelace')
      ..setAttribute('orderId', 'order-77')
      ..setAttribute('sku', 'SKU-9')
      ..end();

    final export = telemetry.exportDiagnostics();

    expect(export.bundleJson, isNot(contains('ada@example.com')));
    expect(export.bundleJson, isNot(contains('Ada Lovelace')));
    expect(export.bundleJson, contains('order-77'));
    expect(export.bundleJson, contains('SKU-9'));
    expect(export.redactedFields, containsAll(['email', 'customerName']));
    expect(export.preservedFields, containsAll(['orderId', 'sku']));
  });

  test('A21 a catalog fetch and a checkout each emit a span with a status', () {
    final telemetry = Telemetry(clock: () => DateTime.utc(2026, 12, 18));

    telemetry.span('catalog.fetch').end();
    telemetry.span('checkout').end(status: 'error');

    expect(telemetry.spans.map((s) => s.name), ['catalog.fetch', 'checkout']);
    expect(telemetry.spans.map((s) => s.status), ['ok', 'error']);
  });
}
