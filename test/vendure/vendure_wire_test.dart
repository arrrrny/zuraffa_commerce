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

  test('U1 the auth header is propagated to the server', () async {
    await transport.send(query(), context: ZfaContext.root());

    expect(server.requests.single.headers['authorization'], 'Bearer test-key');
    expect(server.requests.single.path, '/shop-api');
    expect(server.requests.single.document, contains('activeChannel'));
  });

  test('U2 a GraphQL success decodes the payload', () async {
    server.enqueue(
      const VendureReply(
        body: '{"data":{"activeChannel":{"code":"default"}}}',
      ),
    );

    final result = await transport.send(query(), context: ZfaContext.root());

    expect(result.errorOrNull, isNull);
    expect(result.valueOrNull?.data?['activeChannel'], isA<Map>());
  });

  test('U3 a top-level GraphQL error envelope reaches the caller', () async {
    server.enqueue(
      const VendureReply(
        body:
            '{"errors":[{"message":"Cannot query field","locations":[{"line":1,"column":3}]}]}',
      ),
    );

    final result = await transport.send(query(), context: ZfaContext.root());

    final errors = result.valueOrNull?.errors ?? const <GraphqlError>[];
    expect(errors.map((error) => error.message), contains('Cannot query field'));
  });

  test('U4 an HTTP 500 is a typed failure', () async {
    server.enqueue(
      const VendureReply(status: 500, body: '{"message":"boom"}'),
    );

    final result = await transport.send(query(), context: ZfaContext.root());

    expect(result.errorOrNull, isA<AppFailure>());
  });

  test('U5 malformed JSON is a typed failure', () async {
    server.enqueue(const VendureReply(body: 'not json at all'));

    final result = await transport.send(query(), context: ZfaContext.root());

    expect(result.errorOrNull, isA<AppFailure>());
  });

  test('U6 a slow answer honours the context deadline', () async {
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
}
