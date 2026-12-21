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

  testWidgets('S11 a reopened thread reloads its persisted backlog', (
    tester,
  ) async {
    final chat = chatOn();
    Widget view() => MaterialApp(
      home: SupportChatView(chat: chat, threadId: 'thread-1'),
    );

    await tester.pumpWidget(view());
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Where is my order?');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();
    expect(find.text('Where is my order?'), findsOneWidget);

    // Reopening the route mounts a fresh view: only the persisted store can
    // bring the earlier messages back (the stream does not replay).
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpWidget(view());
    await tester.pumpAndSettle();

    expect(find.text('Where is my order?'), findsOneWidget);
    expect(find.text('Thanks - looking into it now.'), findsOneWidget);
  });

  testWidgets('S12 a failed send keeps the draft and skips the echo', (
    tester,
  ) async {
    final root = registryStore(<ZorphyEntityDescriptor>[
      SupportMessage.descriptor,
    ]);
    final chat = SupportChat(
      messages: _FailingUpsertStore<SupportMessage>(
        adapterOn<SupportMessage>(root, SupportMessage.descriptor),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: SupportChatView(chat: chat, threadId: 'thread-1'),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Where is my order?');
    await tester.tap(find.byIcon(Icons.send));
    await tester.pumpAndSettle();

    expect(find.text('disk full'), findsOneWidget);
    expect(find.text('Thanks - looking into it now.'), findsNothing);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      'Where is my order?',
    );
  });

  testWidgets('S13 a backlog read failure is reported', (tester) async {
    final root = registryStore(<ZorphyEntityDescriptor>[
      SupportMessage.descriptor,
    ]);
    final chat = SupportChat(
      messages: FailingStore<SupportMessage>(
        adapterOn<SupportMessage>(root, SupportMessage.descriptor),
        failReadAll: true,
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: SupportChatView(chat: chat, threadId: 'thread-1'),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('disk full'), findsOneWidget);
  });

  testWidgets('S14 a message with reactions renders them', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: SupportChatView(
          chat: chatOn(),
          threadId: 'thread-1',
          initialMessages: <SupportMessage>[
            SupportMessage.fromTrusted(
              threadId: 'thread-1',
              messageId: 'welcome',
              sender: 'support',
              body: 'Hi!',
              sentAt: DateTime.utc(2026, 12, 17, 12),
              reactions: const <String>['👍'],
            ),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('👍'), findsOneWidget);
  });
}

/// Delegates to a real adapter except for [upsert], which always fails.
final class _FailingUpsertStore<T extends ZorphyEntityBase<Object?>>
    implements ZfaStoreAdapter<T> {
  _FailingUpsertStore(this._inner);

  final ZfaStoreAdapter<T> _inner;

  @override
  ZorphyEntityDescriptor<T> get descriptor => _inner.descriptor;

  @override
  Future<Result<T?, AppFailure>> read(Object key) => _inner.read(key);

  @override
  Future<Result<List<T>, AppFailure>> readAll() => _inner.readAll();

  @override
  Future<Result<T, AppFailure>> decode(
    Map<String, Object?> raw, {
    ZfaComputePool? computePool,
  }) => _inner.decode(raw, computePool: computePool);

  @override
  Future<Result<T, AppFailure>> upsert(T entity) async => Err<T, AppFailure>(
    AppFailure.storage(message: 'disk full', code: 'test.diskFull'),
  );

  @override
  Future<Result<T, AppFailure>> patch(Object key, ZorphyPatch<T> patch) =>
      _inner.patch(key, patch);

  @override
  Future<Result<T?, AppFailure>> compareAndSet(
    Object key,
    bool Function(T? current) predicate,
    T Function(T? current) next,
  ) => _inner.compareAndSet(key, predicate, next);

  @override
  Future<Result<bool, AppFailure>> delete(Object key) => _inner.delete(key);

  @override
  Future<Result<ZfaStoreMutation, AppFailure>> batch(
    void Function(ZfaStoreBatch batch) mutations,
  ) => _inner.batch(mutations);

  @override
  ZfaQuery<T> query({ZorphyFilter<T>? where}) => _inner.query(where: where);

  @override
  Stream<List<T>> watch({ZorphyFilter<T>? where}) => _inner.watch(where: where);

  @override
  Stream<List<T>> watchQuery(
    ZfaQuery<T> query, {
    Duration debounce = Duration.zero,
  }) => _inner.watchQuery(query, debounce: debounce);

  @override
  Future<Result<List<T>, AppFailure>> load() => _inner.load();

  @override
  Future<void> dispose() => _inner.dispose();
}
