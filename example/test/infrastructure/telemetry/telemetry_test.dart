import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';

void main() {
  group('telemetry', () {
    test('U59 a catalog fetch emits one span with a status', () {
      final telemetry = Telemetry();

      telemetry.span('catalog.fetch').end();

      expect(telemetry.spans, hasLength(1));
      expect(telemetry.spans.single.name, 'catalog.fetch');
      expect(telemetry.spans.single.status, 'ok');
    });

    test('U60 a checkout emits one span with a status', () {
      final telemetry = Telemetry();

      telemetry.span('checkout').end(status: 'error');

      expect(telemetry.spans.single.name, 'checkout');
      expect(telemetry.spans.single.status, 'error');
    });

    test('U61 the export redacts email and customer name', () {
      final telemetry = Telemetry();
      telemetry.span('checkout')
        ..setAttribute('email', 'ada@example.com')
        ..setAttribute('customerName', 'Ada Lovelace')
        ..end();

      final export = telemetry.exportDiagnostics();

      expect(export.bundleJson, isNot(contains('ada@example.com')));
      expect(export.bundleJson, isNot(contains('Ada Lovelace')));
      expect(export.redactedFields, containsAll(['email', 'customerName']));
    });

    test('U62 the export preserves order ids and SKUs', () {
      final telemetry = Telemetry();
      telemetry.span('checkout')
        ..setAttribute('orderId', 'order-77')
        ..setAttribute('sku', 'SKU-9')
        ..end();

      final export = telemetry.exportDiagnostics();

      expect(export.bundleJson, contains('order-77'));
      expect(export.bundleJson, contains('SKU-9'));
      expect(export.preservedFields, containsAll(['orderId', 'sku']));
    });

    test(
      'U63 an export while a span is open captures a consistent snapshot',
      () {
        final telemetry = Telemetry();
        final open = telemetry.span('catalog.fetch');

        final export = telemetry.exportDiagnostics();
        open.end(status: 'error');

        expect(export.spanCount, 1);
        expect(export.bundleJson, contains('inProgress'));
        expect(export.bundleJson, isNot(contains('"error"')));
      },
    );
  });
}
