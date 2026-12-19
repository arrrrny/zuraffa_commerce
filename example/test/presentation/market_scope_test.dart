import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';

void main() {
  testWidgets('U10 a market pick reaches the app-wide market scope', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('Account'));
    await tester.pumpAndSettle();

    final dropdown = find.byType(DropdownButton<String>);
    final before = ZfaMarketScope.maybeOf(tester.element(dropdown))!;
    final target = FakeCatalog.marketContexts().firstWhere(
      (candidate) => candidate.countryCode != before.countryCode,
    );
    final targetLabel =
        '${target.currencyCode} · ${target.countryCode}'
        '${target.isRtl ? ' (RTL)' : ''}';

    await tester.tap(dropdown);
    await tester.pumpAndSettle();
    await tester.tap(find.text(targetLabel).last);
    await tester.pumpAndSettle();

    final after = ZfaMarketScope.maybeOf(tester.element(dropdown))!;
    expect(after.countryCode, target.countryCode);
  });
}
