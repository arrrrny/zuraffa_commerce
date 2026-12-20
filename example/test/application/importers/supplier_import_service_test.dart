import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/importers/supplier_import_service.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';
import 'package:zuraffa_commerce/native.dart';

final class _RecordingPool implements ZfaComputePool {
  int runs = 0;

  @override
  Future<Result<O, AppFailure>> run<I, O>(
    I input,
    O Function(I) work, {
    ZfaContext? context,
  }) async {
    runs++;
    return Ok(work(input));
  }
}

final class _FailingPool implements ZfaComputePool {
  @override
  Future<Result<O, AppFailure>> run<I, O>(
    I input,
    O Function(I) work, {
    ZfaContext? context,
  }) async => Err(AppFailure.storage(message: 'pool down'));
}

final class _RawTagConverter extends MarkdownConversionPort {
  const _RawTagConverter();

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async =>
      const Ok(true);

  @override
  Future<Result<MarkdownConversionResult, AppFailure>> convert({
    required String id,
    required String html,
    int? maxInputBytes,
    required ZfaContext context,
  }) async => const Ok(MarkdownConversionResult(markdown: '<b>bold</b>'));
}

void main() {
  final ctx = ZfaContext.root();
  const supplierHtml = '''
<html><body>
<script>alert("steal")</script>
<table><tr><td>Size</td><td>42</td></tr></table>
</body></html>
''';

  group('supplier HTML import', () {
    test('U26 the spec table survives as Markdown', () async {
      final service = SupplierImportService(
        converter: MockMarkdownConversionPort(),
        pool: _RecordingPool(),
      );

      final imported = await service.import(
        documentId: 'doc-1',
        html: supplierHtml,
        context: ctx,
      );

      expect(imported.valueOrNull?.markdown, contains('Size'));
      expect(imported.valueOrNull?.markdown, contains('42'));
    });

    test('U27 script content is stripped', () async {
      final service = SupplierImportService(
        converter: MockMarkdownConversionPort(),
        pool: _RecordingPool(),
      );

      final imported = await service.import(
        documentId: 'doc-1',
        html: supplierHtml,
        context: ctx,
      );

      expect(imported.valueOrNull?.markdown, isNot(contains('steal')));
    });

    test('U28 the conversion runs through the compute pool seam', () async {
      final pool = _RecordingPool();
      final service = SupplierImportService(
        converter: MockMarkdownConversionPort(),
        pool: pool,
      );

      await service.import(
        documentId: 'doc-1',
        html: supplierHtml,
        context: ctx,
      );

      expect(pool.runs, greaterThan(0));
    });

    test('U29 malformed HTML is a typed validation failure', () async {
      final service = SupplierImportService(
        converter: MockMarkdownConversionPort(
          scenario: MockMarkdownScenario.corruptBoundary,
        ),
        pool: _RecordingPool(),
      );

      final imported = await service.import(
        documentId: 'doc-1',
        html: supplierHtml,
        context: ctx,
      );

      expect(imported.errorOrNull, isA<AppFailure>());
    });

    test('U44 an import emits a span naming the document and status', () async {
      final telemetry = Telemetry();
      final service = SupplierImportService(
        converter: MockMarkdownConversionPort(),
        pool: _RecordingPool(),
        telemetry: telemetry,
      );

      await service.import(
        documentId: 'doc-1',
        html: supplierHtml,
        context: ctx,
      );

      final span = telemetry.spans.single;
      expect(span.name, 'ffi.supplier_import');
      expect(span.status, 'ok');
      expect(span.attributes['ffi.document_id'], 'doc-1');
    });

    test('U44 a rejected import ends its span error', () async {
      final telemetry = Telemetry();
      final service = SupplierImportService(
        converter: MockMarkdownConversionPort(
          scenario: MockMarkdownScenario.corruptBoundary,
        ),
        pool: _RecordingPool(),
        telemetry: telemetry,
      );

      await service.import(
        documentId: 'doc-2',
        html: supplierHtml,
        context: ctx,
      );

      expect(telemetry.spans.single.status, 'error');
    });

    test('U44 a failing compute pool is a typed failure', () async {
      final service = SupplierImportService(
        converter: MockMarkdownConversionPort(),
        pool: _FailingPool(),
      );

      final imported = await service.import(
        documentId: 'doc-4',
        html: supplierHtml,
        context: ctx,
      );

      expect(imported.errorOrNull, isA<AppFailure>());
    });

    test('U44 a raw HTML tag in the Markdown is escaped', () async {
      final service = SupplierImportService(
        converter: const _RawTagConverter(),
        pool: _RecordingPool(),
      );

      final imported = await service.import(
        documentId: 'doc-3',
        html: '<b>bold</b>',
        context: ctx,
      );

      expect(imported.valueOrNull?.markdown, contains('&lt;b&gt;'));
    });
  });
}
