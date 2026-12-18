import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_html_to_markdown_ffi/zuraffa_html_to_markdown_ffi.dart';

/// Converts supplier HTML to sanitized Markdown, the sanitizer running on the
/// compute pool rather than the UI isolate.
final class SupplierImportService {
  SupplierImportService({
    required this.converter,
    required this.pool,
    DateTime Function()? clock,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final MarkdownConversionPort converter;
  final ZfaComputePool pool;
  final DateTime Function() _clock;

  Future<Result<SupplierDocument, AppFailure>> import({
    required String documentId,
    required String html,
  }) async {
    final converted = await converter.convert(
      id: documentId,
      html: html,
      context: ZfaContext.root(),
    );
    switch (converted) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        final sanitized = await pool.run<String, String>(
          value.markdown,
          _stripScripts,
        );
        switch (sanitized) {
          case Err(:final failure):
            return Err(failure);
          case Ok(:final value):
            return Ok(
              SupplierDocument.fromTrusted(
                documentId: documentId,
                rawHtml: html,
                markdown: value,
                outcome: 'converted',
                convertedAt: _clock(),
              ),
            );
        }
    }
  }

  static String _stripScripts(String markdown) => markdown.replaceAll(
    RegExp(r'<script[\s\S]*?</script>', caseSensitive: false),
    '',
  );
}
