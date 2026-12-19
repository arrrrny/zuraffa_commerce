import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/messaging/support_chat.dart';
import 'package:zuraffa_commerce_example/src/presentation/support/support_chat_view.dart';

import '../../support/stores.dart';

void main() {
  SupportChat chatOn() {
    final root = registryStore(<ZorphyEntityDescriptor>[
      SupportMessage.descriptor,
    ]);
    return SupportChat(
      messages: adapterOn<SupportMessage>(root, SupportMessage.descriptor),
    );
  }

  SupportMessage welcome() => SupportMessage.fromTrusted(
    threadId: 'thread-1',
    messageId: 'welcome',
    sender: 'support',
    body: 'Hi! How can we help with your order?',
    sentAt: DateTime.utc(2026, 12, 17, 12),
    reactions: const <String>[],
  );

  testWidgets('S9 sending a message appends it and the support echo', (
    tester,
  ) async {
    final chat = chatOn();
    await tester.pumpWidget(
      MaterialApp(
        home: SupportChatView(
          chat: chat,
          threadId: 'thread-1',
          initialMessages: <SupportMessage>[welcome()],
        ),
      ),
    );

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
    await tester.pumpWidget(
      MaterialApp(
        home: SupportChatView(
          chat: chatOn(),
          threadId: 'thread-1',
          initialMessages: <SupportMessage>[welcome()],
        ),
      ),
    );

    await tester.enterText(find.byType(TextField), '   ');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.byType(ListTile), findsOneWidget);
  });
}
