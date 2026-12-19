import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart' hide Order;
import 'package:zuraffa_commerce_example/src/application/console/console_commands.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

void main() {
  late InMemoryZfaStore<Order> orders;
  late Map<String, bool> flags;
  late ZfaWalJournal journal;

  setUp(() {
    orders = InMemoryZfaStore<Order>(
      store: ZfaStore(registry: ZfaTypeRegistry([Order.descriptor])),
      descriptor: Order.descriptor,
    );
    flags = <String, bool>{'checkout_v2': false};
    journal = ZfaWalJournal(InMemoryJournalStorage());
  });

  ConsoleCommands commands() => ConsoleCommands(
    orders: orders,
    flagEnabled: (flag) => flags[flag] ?? false,
    setFlag: (flag, enabled) async {
      flags[flag] = enabled;
      return Ok(enabled);
    },
    queueDepths: () async =>
        (wal: (await journal.readUncommitted()).length, outbox: 0),
  );

  Order order(String id, int amount, String currency) => Order.fromTrusted(
    orderId: id,
    checkoutId: 'checkout-$id',
    total: ZfaMoney(amountMinor: amount, currencyCode: currency),
    status: 'placed',
    placedAt: DateTime.utc(2026, 12, 18),
  );

  group('console commands', () {
    test('U39 listing orders prints id and total per order', () async {
      await orders.upsert(order('o-1', 1000, 'USD'));
      await orders.upsert(order('o-2', 2500, 'EUR'));

      final listed = await commands().listOrders();

      expect(listed.valueOrNull, ['o-1 1000 USD', 'o-2 2500 EUR']);
    });

    test(
      'U40 flipping a flag is visible to the shared service instance',
      () async {
        final console = commands();

        await console.toggleFlag('checkout_v2');

        expect(flags['checkout_v2'], isTrue);
        expect(console.flagEnabled('checkout_v2'), isTrue);
      },
    );

    test('U41 queue depths printed equal the stores\' depths', () async {
      await journal.appendWire(
        intentName: 'upload',
        wirePayload: <String, Object?>{'key': 'k1'},
        replaySafe: true,
      );
      await journal.appendWire(
        intentName: 'upload',
        wirePayload: <String, Object?>{'key': 'k2'},
        replaySafe: true,
      );

      final depths = await commands().inspectQueues();

      expect(depths.valueOrNull?.wal, 2);
      expect(depths.valueOrNull?.outbox, 0);
    });
  });
}
