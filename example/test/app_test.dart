import 'package:flutter_test/flutter_test.dart';

import 'support/pump_app.dart';

void main() {
  testWidgets('the composition root unwraps a live monetization service', (
    tester,
  ) async {
    await pumpExampleApp(tester);

    await tester.tap(find.text('Account').last);
    await tester.pumpAndSettle();

    // The gift-card balance reads the service the demo composition unwraps:
    // an Err at the root would have thrown while this tab built.
    expect(tester.takeException(), isNull);
    expect(find.text('Gift card'), findsOneWidget);
    expect(find.text('Balance 0 minor units'), findsOneWidget);
  });
}
