import 'dart:convert';

import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

/// One span as captured by [Telemetry].
final class SpanRecord {
  SpanRecord({
    required this.name,
    required this.startedAt,
    this.status = 'inProgress',
    Map<String, String>? attributes,
  }) : attributes = attributes ?? <String, String>{};

  final String name;
  final DateTime startedAt;
  final Map<String, String> attributes;
  String status;
}

/// A handle to an open span.
final class SpanHandle {
  SpanHandle._(this._record);

  final SpanRecord _record;

  void setAttribute(String key, String value) =>
      _record.attributes[key] = value;

  void end({String status = 'ok'}) => _record.status = status;
}

/// The example's telemetry seam: spans in, a redacted diagnostic export out.
final class Telemetry {
  Telemetry({DateTime Function()? clock})
    : _clock = clock ?? (() => DateTime.now().toUtc());

  static const Set<String> _piiKeys = <String>{'email', 'customerName'};

  final DateTime Function() _clock;
  final List<SpanRecord> _spans = <SpanRecord>[];
  int _next = 0;

  List<SpanRecord> get spans => List<SpanRecord>.unmodifiable(_spans);

  SpanHandle span(String name) {
    final record = SpanRecord(name: name, startedAt: _clock());
    _spans.add(record);
    return SpanHandle._(record);
  }

  /// Serializes the spans captured so far: PII fields are redacted, order ids
  /// and SKUs are preserved, and an open span is frozen at its current state.
  DiagnosticExport exportDiagnostics() {
    final redacted = <String>{};
    final preserved = <String>{};
    final entries = <Map<String, Object?>>[];
    for (final span in _spans) {
      final attributes = <String, String>{};
      span.attributes.forEach((key, value) {
        if (_piiKeys.contains(key)) {
          attributes[key] = '[REDACTED]';
          redacted.add(key);
        } else {
          attributes[key] = value;
          preserved.add(key);
        }
      });
      entries.add(<String, Object?>{
        'name': span.name,
        'status': span.status,
        'attributes': attributes,
      });
    }
    return DiagnosticExport.fromTrusted(
      exportId: 'export-${_next++}',
      createdAt: _clock(),
      spanCount: _spans.length,
      redactedFields: redacted.toList(),
      preservedFields: preserved.toList(),
      bundleJson: jsonEncode(<String, Object?>{'spans': entries}),
    );
  }
}

/// Opens a span for [name] and stamps every [attributes] entry on it.
SpanHandle? _openSpan(
  Telemetry? telemetry,
  String name,
  Map<String, String> attributes,
) {
  final span = telemetry?.span(name);
  if (span != null) {
    attributes.forEach(span.setAttribute);
  }
  return span;
}

/// Runs [body] inside a span named [name], ending it `ok` on [Ok] and
/// `error` on [Err] or a thrown error.
Future<Result<T, AppFailure>> tracedResult<T>(
  Telemetry? telemetry,
  String name,
  Future<Result<T, AppFailure>> Function() body, {
  Map<String, String> attributes = const <String, String>{},
}) async {
  final span = _openSpan(telemetry, name, attributes);
  try {
    final result = await body();
    span?.end(status: result is Ok ? 'ok' : 'error');
    return result;
  } on Object {
    span?.end(status: 'error');
    rethrow;
  }
}

/// Synchronous [tracedResult].
Result<T, AppFailure> tracedResultSync<T>(
  Telemetry? telemetry,
  String name,
  Result<T, AppFailure> Function() body, {
  Map<String, String> attributes = const <String, String>{},
}) {
  final span = _openSpan(telemetry, name, attributes);
  try {
    final result = body();
    span?.end(status: result is Ok ? 'ok' : 'error');
    return result;
  } on Object {
    span?.end(status: 'error');
    rethrow;
  }
}

/// Runs [body] inside a span named [name], ending it `ok` when the body
/// returns and `error` when it throws.
T tracedValue<T>(
  Telemetry? telemetry,
  String name,
  T Function() body, {
  Map<String, String> attributes = const <String, String>{},
}) {
  final span = _openSpan(telemetry, name, attributes);
  try {
    final value = body();
    span?.end();
    return value;
  } on Object {
    span?.end(status: 'error');
    rethrow;
  }
}
