import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

import '../support/fake_vendure_server.dart';

final class _RecordingInterceptor
    implements ZfaMiddleware<GraphqlRequest, GraphqlWireResponse> {
  final List<String> documents = <String>[];

  @override
  Future<Result<GraphqlWireResponse, AppFailure>> intercept(
    GraphqlRequest input,
    ZfaContext context,
    ZfaNext<GraphqlRequest, GraphqlWireResponse> next,
  ) {
    documents.add(input.document);
    return next(input, context);
  }
}

void main() {
  test(
    'U21 the client runs its interceptor chain around the transport',
    () async {
      final server = await FakeVendureServer.start(
        replies: <VendureReply>[
          const VendureReply(
            body: '{"data":{"activeChannel":{"code":"default"}}}',
          ),
        ],
      );
      final transport = HttpGraphqlTransport(endpoint: server.endpoint);
      final interceptor = _RecordingInterceptor();
      final client = GraphqlClient(
        transport: transport,
        interceptors: <ZfaMiddleware<GraphqlRequest, GraphqlWireResponse>>[
          interceptor,
        ],
      );

      final result = await client.execute(
        const GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
          document: '{ activeChannel { code } }',
          decodeData: BoundaryOk.new,
        ),
        context: ZfaContext.root(),
      );

      expect(interceptor.documents, ['{ activeChannel { code } }']);
      expect(result.errorOrNull, isNull, reason: '${result.errorOrNull}');
      await transport.close();
      await server.close();
    },
  );
}
