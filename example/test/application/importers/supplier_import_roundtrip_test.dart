import 'dart:io';
import 'dart:isolate';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/importers/supplier_import_off_isolate.dart';
import 'package:zuraffa_commerce_example/src/application/importers/supplier_import_service.dart';
import 'package:zuraffa_wasm_platform_interface/zuraffa_wasm_platform_interface.dart';

/// Sendable (top-level) probe: reports the isolate that runs the work.
int _runningIsolateId(int _) => Isolate.current.hashCode;

/// Sendable (top-level) worker that throws, to prove error normalization.
int _explodingWorker(int _) => throw StateError('worker boom');

/// The native engine path, resolved the same way the package's own native
/// test resolves it (environment override, then the per-user install), or
/// null when this host carries no engine.
String? _nativeLibraryPath() {
  for (final name in const [
    'ZURAFFA_HTML_TO_MARKDOWN_FFI_LIB_PATH',
    'HTML_TO_MARKDOWN_FFI_LIB_PATH',
  ]) {
    final value = Platform.environment[name];
    if (value != null && value.isNotEmpty && File(value).existsSync()) {
      return value;
    }
  }
  final home = Platform.environment['HOME'];
  if (home == null) return null;
  final libraryName = Platform.isWindows
      ? 'html_to_markdown_ffi.dll'
      : (Platform.isMacOS || Platform.isIOS
            ? 'libhtml_to_markdown_ffi.dylib'
            : 'libhtml_to_markdown_ffi.so');
  final path = '$home/.html_to_markdown_ffi/$libraryName';
  return File(path).existsSync() ? path : null;
}

/// A supplier catalog product spec: a heading, a script payload that must not
/// survive, and a data table that must become Markdown.
const String _supplierHtml = '''
<!doctype html>
<html><body>
<h1>Trail Runner</h1>
<script>window.__leak = 'steal-me';</script>
<table><tr><td>Size</td><td>42</td></tr></table>
</body></html>
''';

void main() {
  final enginePath = _nativeLibraryPath();

  group('supplier HTML off-isolate round-trip', () {
    test(
      'the isolate pool runs off the UI isolate and honors its contract',
      () async {
        final pool = IsolateComputePool();

        final uiId = Isolate.current.hashCode;
        final probe = await pool.run<int, int>(0, _runningIsolateId);
        expect(probe.isOk, isTrue);
        expect(probe.valueOrNull, isNot(uiId));

        final aborted = ZfaContext.root(
          cancellation: CancellationToken()..cancel(),
        );
        final cancelled = await pool.run<int, int>(
          1,
          _runningIsolateId,
          context: aborted,
        );
        expect(cancelled.isErr, isTrue);
        expect(cancelled.errorOrNull, isA<CancelledFailure>());

        final exploded = await pool.run<int, int>(2, _explodingWorker);
        expect(exploded.isErr, isTrue);
        expect(exploded.errorOrNull, isA<AppFailure>());
      },
    );

    test('the off-isolate factory defaults to the isolate compute pool', () {
      final service = createSupplierImportService();
      expect(service, isA<SupplierImportService>());
      expect(service.pool, isA<IsolateComputePool>());
    });

    test(
      'the off-isolate factory imports the fixture to clean product Markdown',
      () async {
        if (enginePath == null) {
          markTestSkipped(
            'no native markdown engine on this host; the round-trip needs one '
            '(set ZURAFFA_HTML_TO_MARKDOWN_FFI_LIB_PATH or install '
            '~/.html_to_markdown_ffi/libhtml_to_markdown_ffi.so)',
          );
          return;
        }
        final pool = IsolateComputePool();
        final service = createSupplierImportService(
          libraryPath: enginePath,
          pool: pool,
        );

        // The import runs its conversion and sanitization on the isolate pool,
        // which the test above proves executes off the UI isolate.
        final context = ZfaContext.root();
        final first = await service.import(
          documentId: 'supplier-fixture-1',
          html: _supplierHtml,
          context: context,
        );
        final second = await service.import(
          documentId: 'supplier-fixture-1',
          html: _supplierHtml,
          context: context,
        );

        expect(
          first.isOk,
          isTrue,
          reason:
              'first import failed: '
              '${first.errorOrNull?.message}',
        );
        expect(second.isOk, isTrue);

        // The description landed as clean product Markdown.
        final markdown = first.valueOrNull!.markdown;
        expect(markdown, contains('Trail Runner'));
        expect(markdown, contains('Size'));
        expect(markdown, contains('42'));
        expect(markdown, isNot(contains('steal-me')));
        expect(markdown, isNot(contains('window.__leak')));
        expect(markdown, isNot(contains('<script')));
        // Round-trip: re-importing the same fixture is byte-identical.
        expect(second.valueOrNull!.markdown, markdown);
      },
    );
  });
}
