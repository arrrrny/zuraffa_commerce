import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/pump_app.dart';

void main() {
  testWidgets('A27/U36 a tab shortcut dispatches its on-screen action', (
    tester,
  ) async {
    await pumpExampleApp(tester);

    // The on-screen action: tap the Search destination.
    await tester.tap(find.text('Search').last);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Search'), findsOneWidget);

    // Back home by shortcut, then to Search by the matching shortcut.
    await tester.sendKeyEvent(LogicalKeyboardKey.digit1);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppBar, 'Home'), findsOneWidget);

    await tester.sendKeyEvent(LogicalKeyboardKey.digit2);
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(AppBar, 'Search'),
      findsOneWidget,
      reason: 'the digit-2 shortcut lands where the Search tab tap did',
    );
  });
}
