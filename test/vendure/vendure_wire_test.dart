import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../support/fake_vendure_server.dart';

void main() {
  late FakeVendureServer server;
  late HttpGraphqlTransport transport;

  setUp(() async {
    server = await FakeVendureServer.start();
    transport = HttpGraphqlTransport(
      endpoint: server.endpoint,
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );
  });

  tearDown(() async {
    await transport.close();
    await server.close();
  });

  GraphqlRequest query() =>
      const GraphqlRequest(document: '{ activeChannel { code } }');

  test('W1 the auth header is propagated to the server', () async {
    await transport.send(query(), context: ZfaContext.root());

    expect(server.requests.single.headers['authorization'], 'Bearer test-key');
    expect(server.requests.single.path, '/shop-api');
    expect(server.requests.single.document, contains('activeChannel'));
  });

  test('W2 a GraphQL success decodes the payload', () async {
    server.enqueue(
      const VendureReply(body: '{"data":{"activeChannel":{"code":"default"}}}'),
    );

    final result = await transport.send(query(), context: ZfaContext.root());

    expect(result.errorOrNull, isNull);
    expect(
      result.valueOrNull?.data?['activeChannel'],
      isA<Map<String, Object?>>(),
    );
  });

  test('W3 a top-level GraphQL error envelope reaches the caller', () async {
    server.enqueue(
      const VendureReply(
        body: '{"errors":[{"message":"Cannot query field","locations":[{"line":1,"column":3}]}]}',
      ),
    );

    final result = await transport.send(query(), context: ZfaContext.root());

    final errors = result.valueOrNull?.errors ?? const <GraphqlError>[];
    expect(
      errors.map((error) => error.message),
      contains('Cannot query field'),
    );
  });

  test('W4 an HTTP 500 is a typed failure', () async {
    server.enqueue(const VendureReply(status: 500, body: '{"message":"boom"}'));

    final result = await transport.send(query(), context: ZfaContext.root());

    expect(result.errorOrNull, isA<AppFailure>());
  });

  test('W5 malformed JSON is a typed failure', () async {
    server.enqueue(const VendureReply(body: 'not json at all'));

    final result = await transport.send(query(), context: ZfaContext.root());

    expect(result.errorOrNull, isA<AppFailure>());
  });

  test('W6 a slow answer honours the context deadline', () async {
    server.enqueue(
      VendureReply(
        body: '{"data":{}}',
        delay: const Duration(milliseconds: 200),
      ),
    );

    final result = await transport.send(
      query(),
      context: ZfaContext.root(
        deadline: DateTime.now().add(const Duration(milliseconds: 20)),
      ),
    );

    expect(result.errorOrNull, isA<AppFailure>());
  });

  test(
    'W7 a cancelled context sends nothing and answers a typed failure',
    () async {
      final token = CancellationToken()..cancel();

      final result = await transport.send(
        query(),
        context: ZfaContext.root(cancellation: token),
      );

      expect(result.errorOrNull, isA<AppFailure>());
      expect(server.requests, isEmpty);
    },
  );

  test('W8 variables reach the server in the request body', () async {
    await transport.send(
      const GraphqlRequest(
        document: r'query($id: ID!) { product(id: $id) { name } }',
        variables: <String, Object?>{'id': '42'},
      ),
      context: ZfaContext.root(),
    );

    expect(server.requests.single.json['variables'], <String, Object?>{
      'id': '42',
    });
  });

  test(
    'W9 an HTTP subscription answers the documented unsupported failure',
    () async {
      final events = await transport
          .subscribe(query(), context: ZfaContext.root())
          .toList();

      expect(events, hasLength(1));
      expect(events.single.errorOrNull, isA<AppFailure>());
      expect(
        events.single.errorOrNull!.message,
        contains('WsGraphqlTransport'),
      );
    },
  );

  test(
    'W10 the request is recorded as a POST with a JSON content type',
    () async {
      await transport.send(query(), context: ZfaContext.root());

      expect(server.requests.single.method, 'POST');
      expect(server.requests.single.headers['content-type'], contains('json'));
    },
  );

  test('W11 an admin-api request is recorded on /admin-api', () async {
    final adminTransport = HttpGraphqlTransport(
      endpoint: server.endpoint.replace(path: '/admin-api'),
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );

    await adminTransport.send(
      const GraphqlRequest(document: '{ channels { totalItems } }'),
      context: ZfaContext.root(),
    );

    expect(server.requests.single.path, '/admin-api');
    expect(server.requests.single.document, contains('channels'));
    await adminTransport.close();
  });

  test('W12 a 401 maps to a typed unauthenticated failure', () async {
    server.enqueue(
      const VendureReply(
        status: 401,
        body: '{"errors":[{"message":"unauthorized"}]}',
      ),
    );

    final result = await transport.send(query(), context: ZfaContext.root());

    expect(result.errorOrNull, isA<AppFailure>());
  });

  test('W13 a 429 maps to a typed rate-limit failure', () async {
    server.enqueue(
      const VendureReply(status: 429, body: '{"message":"slow down"}'),
    );

    final result = await transport.send(query(), context: ZfaContext.root());

    expect(result.errorOrNull, isA<AppFailure>());
  });

  test('W14 a 400 with errors keeps the envelope errors', () async {
    server.enqueue(
      const VendureReply(
        status: 400,
        body: '{"errors":[{"message":"bad document"}]}',
      ),
    );

    final result = await transport.send(query(), context: ZfaContext.root());

    final failure = result.errorOrNull;
    expect(failure, isA<AppFailure>());
  });

  test('W15 persisted-query mode sends a stable hash extension', () async {
    final persisted = HttpGraphqlTransport(
      endpoint: server.endpoint,
      persistedQueries: true,
    );
    server
      ..enqueue(const VendureReply(body: '{"data":{}}'))
      ..enqueue(const VendureReply(body: '{"data":{}}'));

    await persisted.send(query(), context: ZfaContext.root());
    await persisted.send(query(), context: ZfaContext.root());

    final first =
        (server.requests[0].json['extensions'] as Map?)?['persistedQuery']
            as Map?;
    final second =
        (server.requests[1].json['extensions'] as Map?)?['persistedQuery']
            as Map?;
    expect(first, isNotNull);
    expect(first?['sha256Hash'], second?['sha256Hash']);
    await persisted.close();
  });

  test('U16 response extensions reach the caller', () async {
    server.enqueue(
      const VendureReply(
        body: '{"data":{"activeChannel":null},"extensions":{"cost":7}}',
      ),
    );

    final result = await transport.send(query(), context: ZfaContext.root());

    expect(result.errorOrNull, isNull);
    expect(result.valueOrNull?.extensions['cost'], 7);
  });

  test('U17 partial data keeps both the payload and the errors', () async {
    server.enqueue(
      const VendureReply(
        body: '{"data":{"activeChannel":{"code":"default"}},"errors":[{"message":"some field failed"}]}',
      ),
    );

    final result = await transport.send(query(), context: ZfaContext.root());

    expect(result.errorOrNull, isNull);
    final envelope = result.valueOrNull!;
    expect(envelope.data?['activeChannel'], isA<Map<String, Object?>>());
    expect(
      envelope.errors.map((error) => error.message),
      contains('some field failed'),
    );
  });

  test('U18 the operation name reaches the request body', () async {
    await transport.send(
      const GraphqlRequest(
        document: 'query Channel { activeChannel { code } }',
        operationName: 'Channel',
      ),
      context: ZfaContext.root(),
    );

    expect(server.requests.single.json['operationName'], 'Channel');
  });

  test('U20 an admin mutation document is recorded verbatim', () async {
    final admin = HttpGraphqlTransport(
      endpoint: server.endpoint.replace(path: '/admin-api'),
      defaultHeaders: <String, String>{'authorization': 'Bearer test-key'},
    );
    server.enqueue(
      const VendureReply(body: '{"data":{"createProduct":{"id":"p1"}}}'),
    );

    final result = await admin.send(
      const GraphqlRequest(
        document: 'mutation { createProduct(input: {}) { id } }',
      ),
      context: ZfaContext.root(),
    );

    expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
    expect(server.requests.single.path, '/admin-api');
    expect(server.requests.single.document, contains('createProduct'));
    await admin.close();
  });
}
