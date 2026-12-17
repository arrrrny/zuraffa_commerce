import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ai.dart';
import 'package:zuraffa_commerce_example/app.dart';

void main() {
  Future<void> boot(WidgetTester tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();
  }

  Future<void> selectScenario(WidgetTester tester, String name) async {
    await tester.tap(find.text('Dashboard').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<CommerceScenarioState>));
    await tester.pumpAndSettle();
    await tester.tap(find.text(name).last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
  }

  testWidgets('A2: a no-match search returns an empty result, never an error', (
    tester,
  ) async {
    await boot(tester);

    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'zzz-no-match');
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsNothing);
    expect(find.textContaining('failure'), findsNothing);
  });

  testWidgets('A3: the failure state is a typed failure, not a crash', (
    tester,
  ) async {
    await boot(tester);

    await selectScenario(tester, 'failure');

    expect(find.text('mock network failure'), findsOneWidget);
  });

  testWidgets('A4: the timeout state resolves to a timeout failure', (
    tester,
  ) async {
    await boot(tester);

    await selectScenario(tester, 'timeout');

    expect(find.text('mock catalog timed out'), findsOneWidget);
  });
  testWidgets('A1: browsing a collection returns exactly its products', (
    tester,
  ) async {
    await boot(tester);

    await tester.tap(find.text('Shoes').last);
    await tester.pumpAndSettle();

    expect(find.text('Trail Runner'), findsOneWidget);
    expect(find.text('Alpine Jacket'), findsNothing);
  });
}
