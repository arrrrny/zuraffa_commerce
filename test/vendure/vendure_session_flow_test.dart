import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../support/fake_vendure_server.dart';

void main() {
  test(
    'the session-aware client replays the cart session across calls',
    () async {
      final server = await FakeVendureServer.start();
      server
        ..enqueue(
          const VendureReply(
            body: '{"data":{"addItemToOrder":{"__typename":"Order","id":"o1","lines":[{"id":"l1","quantity":1}]}}}',
            headers: <String, String>{
              'vendure-auth-token': 'tok-1',
              'set-cookie': 'session=abc; Path=/',
            },
          ),
        )
        ..enqueue(
          const VendureReply(
            body: '{"data":{"adjustOrderLine":{"__typename":"Order","lines":[{"id":"l1","quantity":2}]}}}',
          ),
        )
        ..enqueue(
          const VendureReply(
            body:
                '{"data":{"removeOrderLine":{"__typename":"Order","id":"o1"}}}',
          ),
        );

      final module = VendureModule(
        config: VendureConfig(
          endpoint: server.endpoint.toString(),
          apiKey: 'test-key',
        ),
        credentialStore: VendureMemoryCredentialProvider(),
      );
      final started = await module.start(ZfaContext.root());
      expect(started.errorOrNull, isNull, reason: '${started.errorOrNull}');
      final client = module.client;

      GraphqlOperation<Map<String, Object?>, Map<String, Object?>> op(
        String document,
      ) => GraphqlOperation(
        document: document,
        decodeData: (data) => BoundaryOk(data),
      );

      final added = await client.execute(
        op(
          r'mutation { addItemToOrder(productVariantId: "v1", quantity: 1) { __typename } }',
        ),
        context: ZfaContext.root(),
      );
      final adjusted = await client.execute(
        op(
          r'mutation { adjustOrderLine(orderLineId: "l1", quantity: 2) { __typename } }',
        ),
        context: ZfaContext.root(),
      );

      final removed = await client.execute(
        op(r'mutation { removeOrderLine(orderLineId: "l1") { __typename } }'),
        context: ZfaContext.root(),
      );

      expect(added.errorOrNull, isNull, reason: '${added.errorOrNull}');
      expect(adjusted.errorOrNull, isNull, reason: '${adjusted.errorOrNull}');
      expect(removed.errorOrNull, isNull, reason: '${removed.errorOrNull}');
      expect(
        ((adjusted.valueOrNull?.data?['adjustOrderLine'] as Map?)?['lines']
                as List?)
            ?.cast<Map<String, Object?>>()
            .single['quantity'],
        2,
      );
      expect(server.requests, hasLength(3));
      expect(
        server.requests.every(
          (request) => request.headers['vendure-api-key'] == 'test-key',
        ),
        isTrue,
        reason: 'the channel interceptor sends the API key on every request',
      );
      final second = server.requests[1].headers;
      final carried =
          '${second['cookie'] ?? ''}${second['vendure-auth-token'] ?? ''}'
          '${second['authorization'] ?? ''}';
      expect(
        carried,
        isNotEmpty,
        reason: 'the session interceptor replays the session on the next call',
      );
      await server.close();
    },
  );
}
