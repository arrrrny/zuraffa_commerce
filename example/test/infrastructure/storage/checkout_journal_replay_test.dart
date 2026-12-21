import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';

import 'package:zuraffa_commerce_example/src/infrastructure/storage/checkout_journal.dart';

void main() {
  late Set<String> completed;
  late CheckoutJournal journal;

  setUp(() {
    completed = <String>{};
    journal = CheckoutJournal(
      journal: ZfaWalJournal(InMemoryJournalStorage()),
      completed: completed,
    );
  });

  test('U19 a step is journaled pending, then committed', () async {
    final record = await journal.enqueue('checkout.reserve', <String, Object?>{
      'checkoutId': 'co-1',
    });
    expect(record.status, ZfaWalStatus.pending);
    expect((await journal.pending()).map((r) => r.recordId), <String>[
      record.recordId,
    ]);

    await journal.commit(record);

    expect(await journal.pending(), isEmpty);
    expect((await journal.records()).single.status, ZfaWalStatus.committed);
  });

  test('U20 recovery replays only pending records', () async {
    final first = await journal.enqueue('checkout.reserve', <String, Object?>{
      'checkoutId': 'co-1',
    });
    final second = await journal.enqueue('checkout.payment', <String, Object?>{
      'checkoutId': 'co-1',
    });
    final third = await journal.enqueue('checkout.grant', <String, Object?>{
      'checkoutId': 'co-1',
    });
    await journal.commit(second);

    final ran = <String>[];
    final executed = await journal.replay((record) async {
      ran.add(record.recordId);
    });

    expect(executed, 2);
    expect(ran, <String>[first.recordId, third.recordId]);
    expect(await journal.pending(), isEmpty);
  });

  test(
    'U21 a completed step is committed on replay, never run twice',
    () async {
      final record = await journal.enqueue(
        'checkout.payment',
        <String, Object?>{'checkoutId': 'co-1'},
      );
      // The side effect landed and the completion was recorded before a crash:
      // the replay must commit the marker without running the effect again.
      completed.add(record.recordId);

      var runs = 0;
      await journal.replay((_) async {
        runs++;
      });

      expect(runs, 0);
      expect((await journal.records()).single.status, ZfaWalStatus.committed);
    },
  );
}
