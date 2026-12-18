import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/messaging/support_chat.dart';

void main() {
  ZfaStore rootStore() =>
      ZfaStore(registry: ZfaTypeRegistry([SupportMessage.descriptor]));

  SupportChat chatOn() => SupportChat(
    messages: InMemoryZfaStore<SupportMessage>(
      store: rootStore(),
      descriptor: SupportMessage.descriptor,
    ),
  );

  group('support chat', () {
    test('U43 a sent message appears in the thread stream', () async {
      final chat = chatOn();
      final seen = <String>[];
      final sub = chat.messagesFor('thread-1').listen((m) => seen.add(m.body));

      await chat.send('thread-1', 'hello');
      await Future<void>.delayed(Duration.zero);

      expect(seen, ['hello']);
      await sub.cancel();
    });

    test('U44 a support echo is delivered after the buyer message', () async {
      final chat = chatOn();
      final seen = <String>[];
      final sub = chat.messagesFor('thread-1').listen((m) => seen.add(m.body));

      await chat.send('thread-1', 'where is my order?');
      await chat.send('thread-1', 'looking into it', authorRole: 'support');
      await Future<void>.delayed(Duration.zero);

      expect(seen, ['where is my order?', 'looking into it']);
      await sub.cancel();
    });

    test('U45 a reaction attaches to its message', () async {
      final chat = chatOn();
      final sent = await chat.send('thread-1', 'hi');

      final reacted = await chat.react(
        'thread-1',
        sent.valueOrNull!.messageId,
        '👍',
      );

      expect(reacted.valueOrNull?.reactions, ['👍']);
    });

    test('U46 the same reaction twice is idempotent', () async {
      final chat = chatOn();
      final sent = await chat.send('thread-1', 'hi');
      final id = sent.valueOrNull!.messageId;

      await chat.react('thread-1', id, '👍');
      final second = await chat.react('thread-1', id, '👍');

      expect(second.valueOrNull?.reactions, ['👍']);
    });
  });
}
