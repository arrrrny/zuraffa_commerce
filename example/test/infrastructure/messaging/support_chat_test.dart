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

    test('U44 a broken message store is a typed failure', () async {
      final backing = InMemoryZfaStore<SupportMessage>(
        store: rootStore(),
        descriptor: SupportMessage.descriptor,
      );
      final sent = await SupportChat(messages: backing).send('t', 'hi');
      final id = sent.valueOrNull!.messageId;
      final brokenRead = SupportChat(
        messages: _BrokenMessages(backing, failReads: true),
      );
      final brokenWrite = SupportChat(
        messages: _BrokenMessages(backing, failWrites: true),
      );

      expect(
        (await brokenRead.react('t', id, '+')).errorOrNull,
        isA<AppFailure>(),
      );
      expect(
        (await brokenWrite.send('t', 'hi')).errorOrNull,
        isA<AppFailure>(),
      );
      expect(
        (await brokenWrite.react('t', id, '+')).errorOrNull,
        isA<AppFailure>(),
      );
    });

    test('A21 a support message carries its sender and timestamp', () async {
      final chat = chatOn();

      final sent = await chat.send(
        'thread-1',
        'hello',
        authorRole: 'support',
      );
      final stored = (await chat.messages.readAll()).valueOrNull!.single;

      expect(sent.valueOrNull?.sender, 'support');
      expect(stored.sender, 'support');
      expect(stored.sentAt.isUtc, isTrue);
    });

    test('U44 reacting to a missing message is a typed failure', () async {
      final missing = await chatOn().react('thread-1', 'nope', '+');

      expect(missing.errorOrNull, isA<AppFailure>());
    });
  });
}

final class _BrokenMessages implements ZfaStoreAdapter<SupportMessage> {
  _BrokenMessages(
    this._reads, {
    this.failReads = false,
    this.failWrites = false,
  });

  final ZfaStoreAdapter<SupportMessage> _reads;
  final bool failReads;
  final bool failWrites;

  @override
  ZorphyEntityDescriptor<SupportMessage> get descriptor => _reads.descriptor;

  @override
  Future<Result<SupportMessage?, AppFailure>> read(Object key) async =>
      failReads
      ? Err(AppFailure.storage(message: 'read broke'))
      : _reads.read(key);

  @override
  Future<Result<List<SupportMessage>, AppFailure>> readAll() async => failReads
      ? Err(AppFailure.storage(message: 'read broke'))
      : _reads.readAll();

  @override
  Future<Result<SupportMessage, AppFailure>> upsert(
    SupportMessage entity,
  ) async => failWrites
      ? Err(AppFailure.storage(message: 'write broke'))
      : _reads.upsert(entity);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
