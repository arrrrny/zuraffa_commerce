import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/app.dart';

void main() {
  testWidgets('boots and mounts the home tab of the five-tab shell', (
    tester,
  ) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    expect(find.byType(CommerceTabShell), findsOneWidget);
    expect(find.byType(NavigationDestination), findsNWidgets(5));
    expect(find.text('Home tab'), findsOneWidget);
  });

  testWidgets('selecting a destination mounts that surface', (tester) async {
    await tester.pumpWidget(const ZuraffaCommerceExampleApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('Cart'));
    await tester.pumpAndSettle();

    expect(find.text('Cart tab'), findsOneWidget);
  });
}
