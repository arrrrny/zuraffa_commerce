import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/application/identity/cart_merge_service.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

void main() {
  ZfaStore journalStore() =>
      ZfaStore(registry: ZfaTypeRegistry([CartMergeRecord.descriptor]));

  ZfaStoreAdapter<CartMergeRecord> journalOn(ZfaStore store) =>
      InMemoryZfaStore<CartMergeRecord>(
        store: store,
        descriptor: CartMergeRecord.descriptor,
      );

  CartLine line(String cartId, String variant, int qty) => CartLine.fromTrusted(
    cartId: cartId,
    variantKey: variant,
    quantity: qty,
    unitPrice: const ZfaMoney(amountMinor: 1000, currencyCode: 'USD'),
  );

  final at = DateTime.utc(2026, 12, 18);

  Future<({List<CartLine> merged, CartMergeRecord record})> merge(
    CartMergeService service, {
    List<CartLine> guest = const [],
    List<CartLine> customer = const [],
    bool Function(String)? variantExists,
  }) async {
    final result = await service.merge(
      guestSessionId: 'guest-1',
      customerId: 'cust-1',
      now: at,
      guestLines: guest,
      customerLines: customer,
      variantExists: variantExists ?? (_) => true,
      context: ZfaContext.root(),
    );
    return result.valueOrNull!;
  }

  group('cart merge', () {
    test('U8 an empty customer cart receives every guest line', () async {
      final service = CartMergeService(journalOn(journalStore()));

      final out = await merge(
        service,
        guest: [line('g', 'v1', 2), line('g', 'v2', 1)],
      );

      expect(out.merged.map((l) => l.variantKey), ['v1', 'v2']);
      expect(out.record.outcome, 'merged');
      expect(out.record.mergedLineCount, 2);
    });

    test('U9 the same variant sums to one line across both carts', () async {
      final service = CartMergeService(journalOn(journalStore()));

      final out = await merge(
        service,
        guest: [line('g', 'v1', 2)],
        customer: [line('c', 'v1', 1)],
      );

      expect(out.merged, hasLength(1));
      expect(out.merged.single.quantity, 3);
    });

    test(
      'U10 a variant missing from the catalog is dropped and reported',
      () async {
        final service = CartMergeService(journalOn(journalStore()));

        final out = await merge(
          service,
          guest: [line('g', 'gone', 1), line('g', 'v1', 1)],
          variantExists: (variant) => variant != 'gone',
        );

        expect(out.merged.map((l) => l.variantKey), ['v1']);
        expect(out.record.droppedVariantKeys, ['gone']);
      },
    );

    test('U11 a repeat merge for one guest session reports alreadyMerged '
        'and writes nothing', () async {
      final journal = journalOn(journalStore());
      final service = CartMergeService(journal);
      await merge(service, guest: [line('g', 'v1', 1)]);

      final out = await merge(service, guest: [line('g', 'v1', 5)]);

      expect(out.record.outcome, 'alreadyMerged');
      expect(out.merged, isEmpty);
      expect((await journal.read('guest-1')).valueOrNull, isNotNull);
    });

    test(
      'U11b two services sharing the journal merge a guest session once',
      () async {
        final journal = journalOn(journalStore());
        final first = CartMergeService(journal);
        final second = CartMergeService(journal);

        final outcomes = await Future.wait([
          merge(first, guest: [line('g', 'v1', 1)]),
          merge(second, guest: [line('g', 'v1', 1)]),
        ]);

        expect(
          outcomes.map((out) => out.record.outcome),
          unorderedEquals(['merged', 'alreadyMerged']),
        );
      },
    );

    test(
      'U12 an empty guest cart reports noGuestCart and writes no record',
      () async {
        final journal = journalOn(journalStore());
        final service = CartMergeService(journal);

        final out = await merge(service);

        expect(out.record.outcome, 'noGuestCart');
        expect((await journal.read('guest-1')).valueOrNull, isNull);
      },
    );

    test(
      'U13 a merge cannot interleave with an add-to-cart mutation',
      () async {
        final service = CartMergeService(journalOn(journalStore()));
        final events = <String>[];
        final gate = Completer<void>();

        final merging = service.serialized(() async {
          events.add('merge:start');
          await gate.future;
          events.add('merge:end');
        });
        final adding = service.serialized(() async {
          events.add('add');
        });
        gate.complete();
        await Future.wait([merging, adding]);

        expect(events, ['merge:start', 'merge:end', 'add']);
      },
    );

    test('U14 the merge record survives a restart', () async {
      final store = journalStore();
      await merge(
        CartMergeService(journalOn(store)),
        guest: [line('g', 'v1', 1)],
      );

      final restarted = CartMergeService(journalOn(store));
      final out = await merge(restarted, guest: [line('g', 'v1', 9)]);

      expect(out.record.outcome, 'alreadyMerged');
    });
  });
}
