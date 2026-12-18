@Tags(['acceptance'])
library;

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/zuraffa_commerce.dart';
import 'package:zuraffa_commerce/src/bundle/fake_graphql_transport.dart';

import '../support/acceptance.dart';

void main() {
  final context = ZfaContext.root();

  acceptanceTest(
    'A5: the default bundle starts mock-first with zero network',
    () async {
      final bundle = ZuraffaCommerceBundle(config: ZuraffaCommerceConfig());

      expect(await bundle.start(context), isA<Ok<void, AppFailure>>());
      expect(bundle.modules, isNotEmpty);
      expect(bundle.graphqlTransport, isA<FakeGraphqlTransport>());
      expect((bundle.graphqlTransport as FakeGraphqlTransport).sends, 0);

      await bundle.stop();
    },
  );

  acceptanceTest(
    'A6: an explicit market is carried into the bundle unchanged',
    () {
      const market = ZfaMarketContext(
        languageTag: 'ja-JP',
        countryCode: 'JP',
        currencyCode: 'JPY',
        timeZoneId: 'Asia/Tokyo',
        isRtl: false,
      );

      final bundle = ZuraffaCommerceBundle(
        config: ZuraffaCommerceConfig(initialMarket: market),
      );

      expect(bundle.config.initialMarket, market);
    },
  );

  acceptanceTest('A7: a live endpoint swaps only the GraphQL transport', () {
    final endpoint = Uri.parse('https://shop.example/shop-api');
    final mock = ZuraffaCommerceBundle(config: ZuraffaCommerceConfig());
    final live = ZuraffaCommerceBundle(
      config: ZuraffaCommerceConfig(vendureEndpoint: endpoint),
    );

    expect(live.graphqlTransport, isA<HttpGraphqlTransport>());
    expect((live.graphqlTransport as HttpGraphqlTransport).endpoint, endpoint);
    expect(
      live.modules.map((module) => module.id),
      mock.modules.map((module) => module.id),
    );
  });

  acceptanceTest(
    'A8: an unreachable endpoint answers a typed failure',
    () async {
      final bundle = ZuraffaCommerceBundle(
        config: ZuraffaCommerceConfig(
          vendureEndpoint: Uri.parse('https://shop.example/shop-api'),
        ),
        graphqlTransport: FakeGraphqlTransport(
          response: Err<GraphqlWireResponse, AppFailure>(
            AppFailure.network(message: 'unreachable'),
          ),
        ),
      );
      expect(await bundle.start(context), isA<Ok<void, AppFailure>>());

      final port = (bundle.modules.single as GraphqlModule).port;
      final operation =
          GraphqlOperation<Map<String, Object?>, Map<String, Object?>>(
            document: '{ __typename }',
            decodeData: (data) => BoundaryOk<Map<String, Object?>>(data),
          );

      final result = await port.execute(operation, context: context);

      expect(
        result,
        isA<Err<GraphqlResponseEnvelope<Map<String, Object?>>, AppFailure>>(),
      );

      await bundle.stop();
    },
  );

  acceptanceTest(
    'A9: the browser port honors all five scenario states',
    () async {
      final at = DateTime.utc(2026, 12, 17, 12);
      final productUrl = Uri.parse('https://competitor.example/p/1');

      Future<Result<CompetitorPrice?, AppFailure>> priceFor(
        CommerceScenarioState state,
      ) => MockCommerceBrowserAgentPort(
        state: state,
        now: () => at,
        delay: (_) async {},
      ).checkCompetitorPrice(productUrl);

      expect(
        await priceFor(CommerceScenarioState.happyPath),
        isA<Ok<CompetitorPrice?, AppFailure>>(),
      );
      expect(
        await priceFor(CommerceScenarioState.empty),
        isA<Ok<CompetitorPrice?, AppFailure>>(),
      );
      expect(
        await priceFor(CommerceScenarioState.failure),
        isA<Err<CompetitorPrice?, AppFailure>>(),
      );
      expect(
        await priceFor(CommerceScenarioState.timeout),
        isA<Err<CompetitorPrice?, AppFailure>>(),
      );
      expect(
        await priceFor(CommerceScenarioState.cancelled),
        isA<Err<CompetitorPrice?, AppFailure>>(),
      );
    },
  );
}
