import 'dart:convert';

import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_ui/zfa.dart';

import 'package:zuraffa_commerce_example/src/application/studio/studio_service.dart';

/// The real [StudioPort], backed by the fleet SDUI document model.
///
/// The 005 service was built against a scripted stand-in port (misfire M14);
/// the document model has landed, so this adapter validates untrusted
/// `UiScreenDocument` wire JSON at the trust boundary with
/// [UiScreenBoundaryParser] and returns the canonical tree JSON, or a typed
/// [AppFailure] carrying the offending JSON-pointer path(s). The parser never
/// throws and never returns a partial document, so an invalid edit keeps the
/// previous valid tree exactly as the service's contract requires.
final class UiScreenDocumentStudioAdapter implements StudioPort {
  const UiScreenDocumentStudioAdapter();

  @override
  Future<Result<String, AppFailure>> validate(String documentJson) async {
    final Object? decoded;
    try {
      decoded = jsonDecode(documentJson);
    } on FormatException {
      return Err(
        _failure(path: '/', expected: 'valid JSON', actual: 'unparseable'),
      );
    }

    if (decoded is! Map<String, Object?>) {
      return Err(
        _failure(
          path: '/',
          expected: 'a JSON object',
          actual: decoded.runtimeType.toString(),
        ),
      );
    }

    return const UiScreenBoundaryParser()
        .parse(decoded)
        .fold(
          (document) => Ok(jsonEncode(document.toWire())),
          (error) => Err(_failureFromViolations(error.violations)),
        );
  }

  AppFailure _failure({
    required String path,
    required String expected,
    required String actual,
  }) => AppFailure.boundaryViolation(
    message:
        'UiScreenDocument invalid at $path: expected $expected, got $actual',
    violations: <FieldViolation>[
      FieldViolation(path: path, expected: expected, actual: actual),
    ],
  );

  AppFailure _failureFromViolations(List<FieldViolation> violations) {
    final first = violations.first;
    return AppFailure.boundaryViolation(
      message:
          'UiScreenDocument invalid at ${first.path} '
          '(${first.code ?? first.expected}): ${first.actual}',
      violations: violations,
    );
  }
}
