import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/src/bundle/dedupe_key.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

void main() {
  test('an idempotent request keys on document, operation name and '
      'variables', () {
    final request = GraphqlRequest(
      document: 'query Hero { hero }',
      operationName: 'Hero',
      variables: const <String, Object?>{'id': 7},
    );

    expect(commerceDedupeKey(request, 4), 'query Hero { hero }|Hero|{id: 7}');
  });

  test('a non-idempotent request gets a per-call unique key', () {
    final request = GraphqlRequest(
      document: 'mutation { ping }',
      idempotent: false,
    );

    expect(commerceDedupeKey(request, 4), 'unique-4');
    expect(commerceDedupeKey(request, 5), 'unique-5');
  });
}
