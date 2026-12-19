import 'dart:convert';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/telemetry/telemetry.dart';
import 'package:zuraffa_commerce/native.dart';

/// Converts supplier HTML to sanitized Markdown, the sanitizer running on the
/// compute pool rather than the UI isolate.
final class SupplierImportService {
  SupplierImportService({
    required this.converter,
    required this.pool,
    DateTime Function()? clock,
    this.telemetry,
  }) : _clock = clock ?? (() => DateTime.now().toUtc());

  final MarkdownConversionPort converter;
  final ZfaComputePool pool;
  final Telemetry? telemetry;
  final DateTime Function() _clock;

  Future<Result<SupplierDocument, AppFailure>> import({
    required String documentId,
    required String html,
    ZfaContext? context,
  }) => tracedResult(telemetry, 'ffi.supplier_import', () async {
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
          _sanitizeMarkdown,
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
  }, attributes: <String, String>{'ffi.document_id': documentId});

  static final RegExp _scriptOrStyleBlock = RegExp(
    r'<(script|style)\b[\s\S]*?</\1\s*>',
    caseSensitive: false,
  );
  static final RegExp _danglingScriptOrStyleTag = RegExp(
    r'</?(script|style)\b[^>]*>',
    caseSensitive: false,
  );
  static final RegExp _scriptUrl = RegExp(
    r'''((?:href|src)\s*=\s*["']?)\s*(?:javascript|vbscript|data):[^"'\s>]*''',
    caseSensitive: false,
  );
  static final RegExp _rawHtmlTag = RegExp(r'</?[A-Za-z][^>]*>');

  /// Strips script/style payloads, neutralizes script-bearing URLs, and
  /// escapes every remaining raw HTML tag: the Markdown carries no executable
  /// markup, only its text.
  static String _sanitizeMarkdown(String markdown) {
    var out = markdown.replaceAll(_scriptOrStyleBlock, '');
    out = out.replaceAll(_danglingScriptOrStyleTag, '');
    out = out.replaceAll(_scriptUrl, r'$1#');
    return out.replaceAllMapped(
      _rawHtmlTag,
      (match) => const HtmlEscape().convert(match.group(0)!),
    );
  }
}
