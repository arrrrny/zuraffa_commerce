import 'package:zuraffa_graphql/zuraffa_graphql.dart';

/// The dedupe key for one GraphQL request.
///
/// An idempotent request shares a key with its identical peers, derived from
/// its document, operation name and variables. Anything else gets a per-call
/// unique key, so two intentional mutations can never collapse into one.
String commerceDedupeKey(GraphqlRequest request, int uniqueKey) {
  if (!request.idempotent) return 'unique-$uniqueKey';
  return '${request.document}|${request.operationName}|${request.variables}';
}
