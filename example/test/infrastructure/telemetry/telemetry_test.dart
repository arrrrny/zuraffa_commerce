import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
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

    test('U44a a traced result ends its span ok on Ok', () async {
      final telemetry = Telemetry();

      final result = await tracedResult(
        telemetry,
        'agent.test',
        () async => const Ok<int, AppFailure>(7),
        attributes: <String, String>{'agent.kind': 'test'},
      );

      final span = telemetry.spans.single;
      expect(result.valueOrNull, 7);
      expect(span.name, 'agent.test');
      expect(span.status, 'ok');
      expect(span.attributes['agent.kind'], 'test');
    });

    test('U44b a traced result ends its span error on Err', () async {
      final telemetry = Telemetry();

      await tracedResult(
        telemetry,
        'agent.test',
        () async =>
            Err<int, AppFailure>(AppFailure.unexpected(message: 'boom')),
      );

      expect(telemetry.spans.single.status, 'error');
    });

    test('U44c a traced result ends error and rethrows on a throw', () async {
      final telemetry = Telemetry();

      await expectLater(
        tracedResult(
          telemetry,
          'agent.test',
          () async => throw StateError('boom'),
        ),
        throwsStateError,
      );

      expect(telemetry.spans.single.status, 'error');
    });

    test('U44d a traced sync result tracks Ok and Err', () {
      final telemetry = Telemetry();

      tracedResultSync(
        telemetry,
        'studio.test',
        () => const Ok<int, AppFailure>(1),
      );
      tracedResultSync(
        telemetry,
        'studio.test',
        () => Err<int, AppFailure>(AppFailure.unexpected(message: 'no')),
      );

      expect(telemetry.spans.map((span) => span.status), ['ok', 'error']);
    });

    test('U44e a traced value ends ok on return and error on throw', () {
      final telemetry = Telemetry();

      tracedValue(telemetry, 'studio.diff', () => 1);
      expect(
        () => tracedValue<int>(
          telemetry,
          'studio.diff',
          () => throw FormatException('bad json'),
        ),
        throwsFormatException,
      );

      expect(telemetry.spans.map((span) => span.status), ['ok', 'error']);
    });

    test('U44g a traced sync result ends error and rethrows on a throw', () {
      final telemetry = Telemetry();

      expect(
        () => tracedResultSync(
          telemetry,
          'studio.test',
          () => throw StateError('boom'),
        ),
        throwsStateError,
      );

      expect(telemetry.spans.single.status, 'error');
    });

    test('U44f a null telemetry still runs the body', () async {
      final result = await tracedResult(
        null,
        'agent.test',
        () async => const Ok<int, AppFailure>(3),
      );

      expect(result.valueOrNull, 3);
    });
  });
}
