import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/checkout_journal.dart';

void main() {
  late CheckoutJournal journal;

  setUp(() {
    journal = CheckoutJournal(
      journal: ZfaWalJournal(InMemoryJournalStorage()),
      completed: <String>{},
    );
  });

  test('enqueue makes a step pending and commit retires it', () async {
    final record = await journal.enqueue('checkout.reserve', <String, Object?>{
      'checkoutId': 'co-1',
    });

    expect(
      (await journal.pending()).map((candidate) => candidate.recordId),
      <String>[record.recordId],
    );
    expect(await journal.records(), hasLength(1));

    await journal.commit(record);

    expect(await journal.pending(), isEmpty);
    expect((await journal.records()).single.status, ZfaWalStatus.committed);
  });

  test('close retires every pending step unrun', () async {
    await journal.enqueue('checkout.reserve', <String, Object?>{
      'checkoutId': 'co-1',
    });
    await journal.enqueue('checkout.payment', <String, Object?>{
      'checkoutId': 'co-1',
    });

    await journal.close();

    expect(await journal.pending(), isEmpty);
    expect(await journal.records(), hasLength(2));
  });

  test(
    'replay runs each pending step once, honoring the completion set',
    () async {
      final reserve = await journal.enqueue(
        'checkout.reserve',
        <String, Object?>{'checkoutId': 'co-1'},
      );
      await journal.enqueue('checkout.payment', <String, Object?>{
        'checkoutId': 'co-1',
      });
      journal.completed.add(reserve.recordId);

      final ran = <String>[];
      final executed = await journal.replay(
        (record) async => ran.add(record.intentName),
      );

      expect(executed, 1);
      expect(ran, <String>['checkout.payment']);
      expect(await journal.pending(), isEmpty);
    },
  );
}
