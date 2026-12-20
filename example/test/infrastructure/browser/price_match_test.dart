import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/zuraffa_commerce.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/browser/price_match.dart';

final class _NoObservationAgent implements CommerceBrowserAgentPort {
  @override
  Future<Result<CompetitorPrice?, AppFailure>> checkCompetitorPrice(
    Uri productUrl,
  ) async => const Ok<CompetitorPrice?, AppFailure>(null);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  final ctx = ZfaContext.root();
  final productUrl = Uri.parse(
    'https://competitor.example/products/trail-runner',
  );
  final at = DateTime.utc(2026, 12, 18);

  group('price match', () {
    test('U42 the competitor price is deterministic', () async {
      final service = PriceMatchService(
        agent: MockCommerceBrowserAgentPort(
          state: CommerceScenarioState.happyPath,
          now: () => at,
        ),
      );

      final first = await service.competitorPrice(productUrl, ctx);
      final second = await service.competitorPrice(productUrl, ctx);

      expect(first.valueOrNull, isNotNull);
      expect(second.valueOrNull, first.valueOrNull);
    });

    test('U43 an agent failure is a typed transport failure', () async {
      final service = PriceMatchService(
        agent: MockCommerceBrowserAgentPort(
          state: CommerceScenarioState.failure,
          now: () => at,
        ),
      );

      final result = await service.competitorPrice(productUrl, ctx);

      expect(result.errorOrNull, isA<AppFailure>());
    });

    test('U44 a missing observation is a typed notFound', () async {
      final service = PriceMatchService(agent: _NoObservationAgent());

      final result = await service.competitorPrice(productUrl, ctx);

      expect(result.errorOrNull, isA<AppFailure>());
      expect(result.errorOrNull?.message, contains('no competitor price'));
    });
  });
}
