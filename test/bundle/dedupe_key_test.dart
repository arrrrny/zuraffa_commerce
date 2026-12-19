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

    expect(
      commerceDedupeKey(request, () => 4),
      'query Hero { hero }|Hero|{"id":7}',
    );
  });

  test('map key order never changes an idempotent key', () {
    GraphqlRequest request(Map<String, Object?> variables) =>
        GraphqlRequest(document: 'query { hero }', variables: variables);

    expect(
      commerceDedupeKey(request(const {'b': 2, 'a': 1}), () => 0),
      commerceDedupeKey(request(const {'a': 1, 'b': 2}), () => 0),
    );
  });

  test('an int variable never collides with its string form', () {
    GraphqlRequest request(Object? id) => GraphqlRequest(
      document: 'query { hero }',
      variables: <String, Object?>{'id': id},
    );

    expect(
      commerceDedupeKey(request(7), () => 0),
      isNot(commerceDedupeKey(request('7'), () => 0)),
    );
  });

  test('nested maps are sorted and lists keep their order', () {
    GraphqlRequest request(Map<String, Object?> variables) =>
        GraphqlRequest(document: 'query { hero }', variables: variables);

    expect(
      commerceDedupeKey(
        request(const {
          'filter': {
            'b': 2,
            'a': [
              1,
              {'y': 2, 'x': 1},
            ],
          },
        }),
        () => 0,
      ),
      commerceDedupeKey(
        request(const {
          'filter': {
            'a': [
              1,
              {'x': 1, 'y': 2},
            ],
            'b': 2,
          },
        }),
        () => 0,
      ),
    );
    expect(
      commerceDedupeKey(
        request(const {
          'ids': [1, 2],
        }),
        () => 0,
      ),
      isNot(
        commerceDedupeKey(
          request(const {
            'ids': [2, 1],
          }),
          () => 0,
        ),
      ),
    );
  });

  test('a non-idempotent request gets a per-call unique key', () {
    var counter = 0;
    final request = GraphqlRequest(
      document: 'mutation { ping }',
      idempotent: false,
    );

    expect(commerceDedupeKey(request, () => counter++), 'unique-0');
    expect(commerceDedupeKey(request, () => counter++), 'unique-1');
  });

  test('the unique counter is consumed only for non-idempotent requests', () {
    var counter = 0;

    commerceDedupeKey(
      GraphqlRequest(document: 'query { hero }'),
      () => counter++,
    );

    expect(counter, 0);
  });
}
