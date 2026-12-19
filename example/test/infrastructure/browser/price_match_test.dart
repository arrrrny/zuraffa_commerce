import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/zuraffa_commerce.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/browser/price_match.dart';

void main() {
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

      final first = await service.competitorPrice(productUrl);
      final second = await service.competitorPrice(productUrl);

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

      final result = await service.competitorPrice(productUrl);

      expect(result.errorOrNull, isA<AppFailure>());
    });
  });
}
