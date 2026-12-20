import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/src/bundle/fake_graphql_transport.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_bundle.dart';
import 'package:zuraffa_commerce/src/bundle/zuraffa_commerce_config/zuraffa_commerce_config.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';
import 'package:zuraffa_graphql/zuraffa_graphql.dart';

void main() {
  test(
    'an unreachable endpoint returns a typed failure and the breaker opens',
    () async {
      final transport = FakeGraphqlTransport(
        response: Err<GraphqlWireResponse, AppFailure>(
          AppFailure.network(message: 'unreachable'),
        ),
      );
      final bundle = ZuraffaCommerceBundle(
        config: ZuraffaCommerceConfig(
          vendureEndpoint: Uri.parse('https://shop.example/shop-api'),
        ),
        graphqlTransport: transport,
      );
      final context = ZfaContext.root();
      expect(await bundle.start(context), isA<Ok<void, AppFailure>>());

      final module = bundle.modules.whereType<GraphqlModule>().single;
      final port = module.port;
      final operation =
          GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
            document: '{ __typename }',
            decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
          );

      // Each request retries up to three attempts inside the breaker.
      for (var i = 0; i < 3; i++) {
        final result = await port.execute(operation, context: context);
        expect(
          result,
          isA<Err<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>>(),
        );
      }
      expect(transport.sends, 9, reason: '3 requests x 3 retry attempts');

      // Three breaker-visible failures tripped it: the fourth request
      // fast-fails and the transport is never reached again.
      final fastFail = await port.execute(operation, context: context);
      expect(
        fastFail,
        isA<Err<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>>(),
      );
      expect(
        transport.sends,
        9,
        reason: 'an open breaker must not call the transport',
      );

      await bundle.stop();
    },
  );
}
