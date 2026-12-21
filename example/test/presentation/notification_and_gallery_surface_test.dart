import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets(
    'a notification tap opens its target and a second tap is a no-op',
    (tester) async {
      await pumpExampleApp(tester);

      await tester.tap(find.byIcon(Icons.notifications));
      await tester.pumpAndSettle();
      expect(find.text('Order o-1 shipped'), findsOneWidget);

      await tester.tap(find.text('Order o-1 shipped'));
      await tester.pumpAndSettle();
      expect(find.text('Order o-1 is on its way.'), findsOneWidget);
      Navigator.of(tester.element(find.text('Order o-1 is on its way.'))).pop();
      await tester.pumpAndSettle();

      // The notification is consumed: tapping it again opens nothing.
      await tester.tap(find.text('Order o-1 shipped'));
      await tester.pumpAndSettle();
      expect(find.text('Order o-1 is on its way.'), findsNothing);

      await tester.tap(find.text('Back in stock'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.add_shopping_cart), findsWidgets);
    },
  );

  testWidgets('the merchant dashboard uploads a gallery image', (tester) async {
    await pumpExampleApp(tester);

    await tester.tap(find.text('Dashboard').last);
    await tester.pumpAndSettle();
    expect(find.text('Merchant gallery'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.upload));
    await tester.pumpAndSettle();

    expect(find.text('Uploaded gallery.png'), findsOneWidget);
    expect(
      find.byKey(const ValueKey<String>('gallery-gallery.png')),
      findsOneWidget,
    );
  });
}
