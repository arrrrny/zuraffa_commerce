import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../support/fake_vendure_server.dart';
import '../support/vendure_live_auth.dart';

void main() {
  late FakeVendureServer server;

  setUp(() async {
    server = await FakeVendureServer.start();
  });

  tearDown(() => server.close());

  test('the admin API key header carries the bare key', () async {
    final admin = adminApiKeyTransport(server.endpoint, 'id:secret');

    await admin.send(
      const GraphqlRequest(document: '{ channels { totalItems } }'),
      context: ZfaContext.root(),
    );
    await admin.close();

    expect(server.requests.single.path, '/admin-api');
    // Vendure reads the key from `apiKeyHeaderKey` ('vendure-api-key' by
    // default), on the Admin API as on the Shop API — NOT from an
    // `Authorization: Bearer` header (issue #63). The key travels verbatim.
    expect(
      server.requests.single.headers['vendure-api-key'],
      'id:secret',
      reason: 'the key must travel verbatim, with no characters appended',
    );
    expect(
      server.requests.single.headers['authorization'],
      isNull,
      reason: 'Vendure never reads the API key from the Authorization header',
    );
  });
}
