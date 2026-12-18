import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/checkout_journal.dart';

void main() {
  test(
    'U13 the fault store completes a crashed WAL entry exactly once',
    () async {
      final storage = InMemoryJournalStorage();
      final completed = <String>{};
      final wal = ZfaWalJournal(storage);
      final journal = CheckoutJournal(journal: wal, completed: completed);
      await journal.enqueue('checkout', <String, Object?>{'orderId': 'o-1'});

      // The side effect lands and is recorded, then the process "crashes"
      // before the WAL commit marker.
      await expectLater(
        journal.replay((record) async {
          completed.add(record.recordId);
          throw StateError('crash before markCommitted');
        }),
        throwsStateError,
      );
      expect(await wal.readUncommitted(), hasLength(1));

      var reruns = 0;
      await journal.replay((_) async => reruns++);

      expect(reruns, 0);
      expect(await wal.readUncommitted(), isEmpty);
    },
  );
}
