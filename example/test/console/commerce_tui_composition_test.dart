import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart' hide Order;
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/xray/zfa_xray.dart';

import '../../bin/commerce_tui.dart' show composeTui, runCli;

void main() {
  test(
    'real composition: orders/flags/queues live against ZuraffaCommerceBundle',
    () async {
      final session = await composeTui();
      addTearDown(session.dispose);

      // orders are read from the shared container store, not a demo stand-in
      await session.orders.upsert(
        Order.fromTrusted(
          orderId: 'o-1',
          checkoutId: 'c-1',
          total: const ZfaMoney(amountMinor: 1000, currencyCode: 'USD'),
          status: 'placed',
          placedAt: DateTime.utc(2026, 12, 18),
        ),
      );
      var out = StringBuffer();
      expect(await runCli(['orders'], session.commands, out), 0);
      expect(out.toString(), contains('o-1 1000 USD'));

      // queues report the LIVE ZfaWalJournal depth, not a hardcoded zero:
      // appending one entry must show wal=1.
      await session.bootstrap.walJournal.appendWire(
        intentName: 'upload',
        wirePayload: <String, Object?>{'k': 'v'},
        replaySafe: true,
      );
      out = StringBuffer();
      expect(await runCli(['queues'], session.commands, out), 0);
      expect(out.toString(), contains('wal=1'));
      // outbox matches the real outbox storage depth (not hardcoded)
      final realOutbox =
          (await session.bootstrap.outboxStorage.readPending()).length;
      expect(out.toString(), contains('outbox=$realOutbox'));

      // flags toggle through the shared flag source
      out = StringBuffer();
      expect(
        await runCli(['flags', 'toggle', 'checkout_v2'], session.commands, out),
        0,
      );
      expect(out.toString(), contains('checkout_v2=true'));

      // X-Ray API is bound and queryable
      expect(ZfaXray.current, same(session.probe));
      expect(session.probe.query('orders'), isNotNull);
    },
  );
}
