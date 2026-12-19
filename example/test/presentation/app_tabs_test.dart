import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';

void main() {
  testWidgets('every tab opens without an error', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    for (final label in <String>[
      'Home',
      'Search',
      'Cart',
      'Dashboard',
      'Account',
    ]) {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'tab $label');
    }

    await tester.tap(find.text('Home').last);
    await tester.pumpAndSettle();
    await tester.tap(
      find.widgetWithText(ChoiceChip, FakeCatalog.collections().first.title),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ChoiceChip, 'All'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}
