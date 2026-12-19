import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/checkout_journal.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/media_outbox.dart';

void main() {
  late InMemoryJournalStorage storage;
  late ZfaWalJournal journal;

  setUp(() {
    storage = InMemoryJournalStorage();
    journal = ZfaWalJournal(storage);
  });

  Future<ZfaWalRecord> enqueue(String id) => journal.appendWire(
    intentName: 'checkout',
    wirePayload: {'orderId': id},
    replaySafe: true,
  );

  group('checkout journal', () {
    test('U28 committed WAL entries replay exactly once on restart', () async {
      await enqueue('a');
      await enqueue('b');
      final completed = <String>{};
      var runs = 0;
      final service = CheckoutJournal(journal: journal, completed: completed);

      final executed = await service.replay((record) async {
        runs++;
        completed.add(record.recordId);
      });

      expect(executed, 2);
      expect(runs, 2);
      expect(await journal.readUncommitted(), isEmpty);

      final restarted = CheckoutJournal(
        journal: ZfaWalJournal(storage),
        completed: completed,
      );
      final rerun = await restarted.replay(
        (_) async => fail('a committed entry must not run again'),
      );
      expect(rerun, 0);
    });

    test(
      'U29 a crash mid-WAL leaves the entry pending and it completes once',
      () async {
        await enqueue('a');
        final completed = <String>{};
        final service = CheckoutJournal(journal: journal, completed: completed);

        await expectLater(
          service.replay((record) async {
            completed.add(record.recordId);
            throw StateError('crash before markCommitted');
          }),
          throwsStateError,
        );
        expect(await journal.readUncommitted(), hasLength(1));

        var reruns = 0;
        await service.replay((_) async => reruns++);

        expect(reruns, 0);
        expect(await journal.readUncommitted(), isEmpty);
      },
    );

    test('U30 completed entries are never re-executed', () async {
      // The U29 crash shape: the side effect landed and was recorded, but the
      // WAL commit marker never did.
      final pending = await enqueue('a');
      final completed = <String>{pending.recordId};
      final service = CheckoutJournal(journal: journal, completed: completed);

      var runs = 0;
      final executed = await service.replay((_) async => runs++);

      expect(runs, 0);
      expect(executed, 0);
      expect(await journal.readUncommitted(), isEmpty);
    });
  });

  group('media outbox', () {
    test(
      'U31 the outbox retains a failed media op and drains it on success',
      () async {
        final outbox = MediaOutbox(journal);
        await outbox.enqueue('upload-gallery', {'key': 'k1'});

        final failed = await outbox.drain(
          (_) async => throw StateError('bucket down'),
        );
        expect(failed.sent, 0);
        expect(failed.lastFailure, isA<AppFailure>());
        expect(failed.lastFailure?.message, contains('bucket down'));
        expect(await journal.readUncommitted(), hasLength(1));

        final drained = await outbox.drain((_) async {});
        expect(drained.sent, 1);
        expect(drained.lastFailure, isNull);
        expect(await journal.readUncommitted(), isEmpty);
      },
    );
  });
}
