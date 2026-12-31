/// Scripted adapters for the tool screens, standing in for platform seams that
/// are not wired in the example (the code-editor document validator, the WASM
/// rule sandbox, the OCR engine and the markdown/compute pool). They are the
/// example's injection points; each is deterministic so the screens are testable.
///
/// - [ScriptedRuleSandboxPort]: evaluates a merchant `wasm:` rule as a fixed
///   percentage off the subtotal, or answers a typed failure for empty input.
/// - [ScriptedStudioPort]: validates a JSON document as a rooted object and
///   returns its canonical text, or a typed failure for malformed input.
/// - [FixtureOcrEngine]: returns a canned receipt for any non-empty image and
///   a typed failure for empty input.
/// - [ScriptedMarkdownConversionPort]: turns a tiny HTML subset into Markdown.
/// - [ScriptedComputePool]: runs the sanitizer inline (single compute).
library;

import 'dart:convert';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/native.dart';

import '../../application/pricing/promo_engine.dart';
import '../../application/scanning/scan_service.dart';
import '../../application/studio/studio_service.dart';

final class ScriptedRuleSandboxPort implements RuleSandboxPort {
  const ScriptedRuleSandboxPort();

  @override
  Future<Result<int, AppFailure>> evaluate(
    String source,
    Map<String, int> inputs,
  ) async {
    final subtotal = inputs['subtotalMinor'] ?? 0;
    if (source.trim().isEmpty) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'empty rule script',
          violations: const <FieldViolation>[],
        ),
      );
    }
    return Ok(subtotal - (subtotal ~/ 10));
  }
}

final class ScriptedStudioPort implements StudioPort {
  const ScriptedStudioPort();

  @override
  Future<Result<String, AppFailure>> validate(String documentJson) async {
    final decoded = _tryParse(documentJson);
    if (decoded == null) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'document must be a JSON object',
          violations: const <FieldViolation>[],
        ),
      );
    }
    if (!decoded.containsKey('root')) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'document is missing its root node',
          violations: const <FieldViolation>[],
        ),
      );
    }
    return Ok(_canonical(decoded));
  }
}

final class FixtureOcrEngine implements OcrEnginePort {
  const FixtureOcrEngine();

  @override
  Future<Result<String, AppFailure>> extractText(List<int> image) async {
    if (image.isEmpty) {
      return Err(
        AppFailure.boundaryViolation(
          message: 'empty image',
          violations: const <FieldViolation>[],
        ),
      );
    }
    return Ok('ACME STORE\nSKU-001 TOTAL 12999');
  }
}

final class ScriptedMarkdownConversionPort extends MarkdownConversionPort {
  const ScriptedMarkdownConversionPort();

  @override
  Future<Result<bool, AppFailure>> isSupported(ZfaContext context) async =>
      const Ok(true);

  @override
  Future<Result<MarkdownConversionResult, AppFailure>> convert({
    required String id,
    required String html,
    int? maxInputBytes,
    required ZfaContext context,
  }) async => Ok(MarkdownConversionResult(markdown: _htmlToMarkdown(html)));
}

String _htmlToMarkdown(String html) => html
    .replaceAllMapped(
      RegExp(r'<h1>(.*?)</h1>'),
      (match) => '# ${match.group(1)}',
    )
    .replaceAllMapped(
      RegExp(r'<h2>(.*?)</h2>'),
      (match) => '## ${match.group(1)}',
    )
    .replaceAllMapped(RegExp(r'<p>(.*?)</p>'), (match) => match.group(1)!)
    .replaceAll(RegExp(r'<br\s*/?>'), '\n')
    .replaceAll(RegExp(r'<[^>]+>'), '');

final class ScriptedComputePool implements ZfaComputePool {
  const ScriptedComputePool();

  @override
  Future<Result<O, AppFailure>> run<I, O>(
    I input,
    O Function(I) work, {
    ZfaContext? context,
  }) async => Ok(work(input));
}

Map<String, dynamic>? _tryParse(String json) {
  try {
    return jsonDecode(json) as Map<String, dynamic>;
  } catch (_) {
    return null;
  }
}

String _canonical(Map<String, dynamic> map) => jsonEncode(map);
