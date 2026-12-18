import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce/testing.dart';

void main() {
  test('the testing barrel exports the fleet testing surface', () {
    final port = MockCommerceBrowserAgentPort(
      state: CommerceScenarioState.happyPath,
      now: () => DateTime.utc(2026, 12, 18),
    );

    expect(port, isA<CommerceBrowserAgentPort>());
    expect(InMemoryJournalStorage(), isA<ZfaJournalStorage>());
  });
}
