import 'dart:convert';

import 'package:zuraffa_graphql/zuraffa_graphql.dart';

/// The dedupe key for one GraphQL request.
///
/// An idempotent request shares a key with its identical peers, derived from
/// its document, operation name and variables. Anything else gets a per-call
/// unique key, so two intentional mutations can never collapse into one.
///
/// The variables are encoded canonically: map keys are sorted at every depth
/// before JSON-encoding, so insertion order cannot split equal requests and
/// value types (`7` vs `'7'`) cannot collide.
String commerceDedupeKey(GraphqlRequest request, int Function() uniqueKey) {
  if (!request.idempotent) return 'unique-${uniqueKey()}';
  final variables = jsonEncode(_canonicalJson(request.variables));
  return '${request.document}|${request.operationName}|$variables';
}

Object? _canonicalJson(Object? value) {
  if (value is Map) {
    final entries = value.entries.toList()
      ..sort((a, b) => a.key.toString().compareTo(b.key.toString()));
    return <String, Object?>{
      for (final entry in entries)
        entry.key.toString(): _canonicalJson(entry.value),
    };
  }
  if (value is List) return value.map(_canonicalJson).toList();
  return value;
}
