import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce_example/src/presentation/support/support_chat_view.dart';

void main() {
  testWidgets('S9 sending a message appends it and the support echo', (
    tester,
  ) async {
    await tester.pumpWidget(const MaterialApp(home: SupportChatView()));

    expect(find.text('Hi! How can we help with your order?'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Where is my order?');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('Where is my order?'), findsOneWidget);
    expect(find.text('Thanks - looking into it now.'), findsOneWidget);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
  });

  testWidgets('S10 an empty message sends nothing', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: SupportChatView()));

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsOneWidget);
  });
}
