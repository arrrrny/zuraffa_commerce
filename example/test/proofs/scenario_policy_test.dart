import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/testing.dart';

void main() {
  test(
    'U15 each of the five scenario states is observed as documented',
    () async {
      final at = DateTime.utc(2026, 12, 18);
      final url = Uri.parse('https://competitor.example/p/1');

      for (final state in CommerceScenarioState.values) {
        final port = MockCommerceBrowserAgentPort(state: state, now: () => at);
        final result = await port.checkCompetitorPrice(url);
        switch (state) {
          case CommerceScenarioState.happyPath:
            expect(result.valueOrNull, isNotNull, reason: state.name);
          case CommerceScenarioState.empty:
            expect(result.valueOrNull, isNull, reason: state.name);
          case CommerceScenarioState.failure:
          case CommerceScenarioState.timeout:
          case CommerceScenarioState.cancelled:
            expect(result.errorOrNull, isA<AppFailure>(), reason: state.name);
        }
      }
    },
  );
}
