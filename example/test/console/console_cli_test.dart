import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart' hide Order;
import 'package:zuraffa_commerce_example/src/application/console/console_commands.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

import '../../bin/commerce_tui.dart' show runCli;

void main() {
  late InMemoryZfaStore<Order> orders;
  late Map<String, bool> flags;

  setUp(() {
    orders = InMemoryZfaStore<Order>(
      store: ZfaStore(registry: ZfaTypeRegistry([Order.descriptor])),
      descriptor: Order.descriptor,
    );
    flags = <String, bool>{'checkout_v2': false};
  });

  ConsoleCommands commands() => ConsoleCommands(
    orders: orders,
    flagEnabled: (flag) => flags[flag] ?? false,
    setFlag: (flag, enabled) async {
      flags[flag] = enabled;
      return Ok(enabled);
    },
    queueDepths: () async => (wal: 1, outbox: 2),
  );

  Future<({int code, String out})> run(List<String> args) async {
    final buffer = StringBuffer();
    final code = await runCli(args, commands(), buffer);
    return (code: code, out: buffer.toString());
  }

  group('commerce_tui CLI', () {
    test('orders prints one line per stored order', () async {
      await orders.upsert(
        Order.fromTrusted(
          orderId: 'o-1',
          checkoutId: 'c-1',
          total: const ZfaMoney(amountMinor: 1000, currencyCode: 'USD'),
          status: 'placed',
          placedAt: DateTime.utc(2026, 12, 18),
        ),
      );

      final result = await run(['orders']);

      expect(result.code, 0);
      expect(result.out, contains('o-1 1000 USD'));
    });

    test('flags toggle flips the shared flag', () async {
      final result = await run(['flags', 'toggle', 'checkout_v2']);

      expect(result.code, 0);
      expect(flags['checkout_v2'], isTrue);
      expect(result.out, contains('checkout_v2=true'));
    });

    test('queues prints the store depths', () async {
      final result = await run(['queues']);

      expect(result.code, 0);
      expect(result.out, contains('wal=1 outbox=2'));
    });

    test('an unknown command is a usage error', () async {
      final result = await run(['nope']);

      expect(result.code, 64);
      expect(result.out, contains('usage'));
    });
  });
}
