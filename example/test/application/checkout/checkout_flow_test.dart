import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart' hide Collection, Order, Product;
import 'package:zuraffa_commerce/plugins.dart'
    show
        InMemorySubscriptionStore,
        Product,
        PurchaseException,
        PurchaseOutcome,
        PurchaseService,
        PurchaseStatus,
        ScriptedPurchasePort,
        SubscriptionService;
import 'package:zuraffa_commerce_example/src/application/checkout/checkout_flow.dart';
import 'package:zuraffa_commerce_example/src/application/checkout/monetization.dart';
import 'package:zuraffa_commerce_example/src/application/checkout/three_ds.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/storage/checkout_journal.dart';

/// An [ZfaJournalStorage] that can throw on the n-th commit, the crash shape
/// between a step's side effect and its WAL commit marker.
final class _FailingStorage implements ZfaJournalStorage {
  _FailingStorage(this._inner);

  final ZfaJournalStorage _inner;
  int commits = 0;
  int? failOnCommit;

  @override
  Future<void> append(ZfaWalRecord record) => _inner.append(record);

  @override
  Future<void> markCommitted(
    String recordId, {
    Map<String, Object?>? commitMetadata,
  }) {
    commits++;
    if (commits == failOnCommit) throw StateError('injected WAL fault');
    return _inner.markCommitted(recordId, commitMetadata: commitMetadata);
  }

  @override
  Future<List<ZfaWalRecord>> readUncommitted() => _inner.readUncommitted();

  @override
  Future<List<ZfaWalRecord>> readAll() => _inner.readAll();

  @override
  Future<void> compactThrough(int sequenceNumber) =>
      _inner.compactThrough(sequenceNumber);

  @override
  Future<int> maxSequence() => _inner.maxSequence();
}

/// One checkout world: a WAL, the placed-order upsert, the cart callbacks and
/// the monetization services.
final class _Harness {
  _Harness({
    int? failOnCommit,
    ScriptedPurchasePort? purchasePort,
    this.failPlaceOrder = false,
  }) : purchasePort =
           purchasePort ??
           ScriptedPurchasePort(
             outcome: const PurchaseOutcome(
               transactionId: 'tx-gift-1',
               productId: 'giftcard.25.usd',
               status: PurchaseStatus.purchased,
               purchasedAt: 1700000000000,
             ),
           ) {
    storage = _FailingStorage(InMemoryJournalStorage())
      ..failOnCommit = failOnCommit;
    journal = CheckoutJournal(
      journal: ZfaWalJournal(storage),
      completed: completed,
    );
    flow = CheckoutFlow(
      journal: journal,
      placeOrder: _placeOrder,
      lockCart: () => locks++,
      restoreCart: () => restores++,
      now: () => _at,
    );
    monetization = MonetizationService(
      purchases: PurchaseService(port: this.purchasePort),
      subscriptions: SubscriptionService(
        store: subscriptionStore,
        now: () => 1700000000000,
      ),
      userId: 'cust-1',
    );
  }

  static final DateTime _at = DateTime.utc(2026, 12, 19);

  final Map<String, Order> orders = <String, Order>{};
  final Set<String> completed = <String>{};
  int placeCalls = 0;
  int locks = 0;
  int restores = 0;

  final ScriptedPurchasePort purchasePort;

  /// The caller context every run is threaded with.
  final ZfaContext context = ZfaContext.root();

  /// Whether placing the order throws a typed [AppFailure].
  final bool failPlaceOrder;
  final InMemorySubscriptionStore subscriptionStore = InMemorySubscriptionStore(
    products: <Product>[
      Product.fromTrusted(
        id: 'plus-entitlement',
        storeId: MonetizationService.zuraffaPlusProductId,
        title: 'Zuraffa Plus',
        description: 'VIP membership',
        priceMicros: 9990000,
        currency: 'USD',
        period: 'P1M',
      ),
    ],
  );

  late final _FailingStorage storage;
  late final CheckoutJournal journal;
  late final CheckoutFlow flow;
  late final MonetizationService monetization;

  Order _placeOrder({
    required String orderId,
    required String checkoutId,
    required ZfaMoney total,
    required DateTime placedAt,
  }) {
    placeCalls++;
    if (failPlaceOrder) {
      throw AppFailure.storage(
        message: 'the order store is down',
        code: 'order_store_down',
      );
    }
    return orders.putIfAbsent(
      orderId,
      () => Order.fromTrusted(
        orderId: orderId,
        checkoutId: checkoutId,
        total: total,
        status: 'placed',
        placedAt: placedAt,
      ),
    );
  }
}

CheckoutRequest request({
  String checkoutId = 'co-1',
  String? giftCard,
  bool vip = false,
}) => CheckoutRequest(
  checkoutId: checkoutId,
  cartId: 'cart-1',
  lines: <CartLine>[
    CartLine.fromTrusted(
      cartId: 'cart-1',
      variantKey: 'SKU-002-USD',
      quantity: 1,
      unitPrice: const ZfaMoney(amountMinor: 12999, currencyCode: 'USD'),
    ),
  ],
  total: const ZfaMoney(amountMinor: 12999, currencyCode: 'USD'),
  giftCardProductId: giftCard,
  applyVipPromo: vip,
);

void main() {
  group('checkout flow', () {
    test(
      'A13 every checkout step is journaled and committed in order',
      () async {
        final harness = _Harness();
        final threeDs = ScriptedThreeDsChallenge();

        final receipt = (await harness.flow.run(
          request(),
          threeDs: threeDs,
          monetization: harness.monetization,
          context: harness.context,
        )).valueOrNull!;

        final records = await harness.journal.records();
        expect(records.map((record) => record.intentName), <String>[
          'checkout.reserve',
          'checkout.payment',
          'checkout.grant',
        ]);
        expect(
          records.every((record) => record.status == ZfaWalStatus.committed),
          isTrue,
        );
        expect(receipt.session.step, 'done');
        expect(receipt.session.paymentRef, 'pay-co-1');
        expect(harness.orders.keys.toList(), <String>['order-co-1']);
        expect(harness.locks, 1);
        expect(threeDs.challenges, hasLength(1));
      },
    );

    test(
      'A13b a finished checkout resumes without re-running a step',
      () async {
        final harness = _Harness();
        await harness.flow.run(
          request(),
          threeDs: ScriptedThreeDsChallenge(),
          monetization: harness.monetization,
          context: harness.context,
        );

        final threeDs = ScriptedThreeDsChallenge(
          verdicts: const <ThreeDsVerdict>[ThreeDsVerdict.declined],
        );
        final receipt = (await harness.flow.run(
          request(),
          threeDs: threeDs,
          monetization: harness.monetization,
          context: harness.context,
        )).valueOrNull!;

        expect(receipt.resumedSteps, 0);
        expect(threeDs.challenges, isEmpty);
        expect(harness.orders, hasLength(1));
      },
    );

    test('A14 a fault after the 3DS effect charges once on resume', () async {
      final harness = _Harness(failOnCommit: 2);
      final first = await harness.flow.run(
        request(),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );
      expect(first.isErr, isTrue);
      expect(harness.orders, isEmpty);

      final threeDs = ScriptedThreeDsChallenge();
      final second = (await harness.flow.run(
        request(),
        threeDs: threeDs,
        monetization: harness.monetization,
        context: harness.context,
      )).valueOrNull!;

      expect(second.resumedSteps, 1);
      expect(threeDs.challenges, isEmpty);
      expect(harness.orders, hasLength(1));
    });

    test('A14b a fault after the grant effect places one order', () async {
      final harness = _Harness(failOnCommit: 3);
      final first = await harness.flow.run(
        request(giftCard: 'giftcard.25.usd'),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );
      expect(first.isErr, isTrue);
      expect(harness.orders, hasLength(1));

      final second = (await harness.flow.run(
        request(giftCard: 'giftcard.25.usd'),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      )).valueOrNull!;

      expect(second.order.orderId, 'order-co-1');
      expect(harness.orders, hasLength(1));
      expect(harness.purchasePort.purchaseIntents, hasLength(1));
      expect(
        harness.monetization.balanceMinor(ZfaContext.root()).valueOrNull,
        2500,
      );
    });

    test('A14f a resumed grant keeps the receipt fields', () async {
      final harness = _Harness(failOnCommit: 3);
      await harness.monetization.subscribeZuraffaPlus(ZfaContext.root());
      final first = await harness.flow.run(
        request(giftCard: 'giftcard.25.usd', vip: true),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );
      expect(first.isErr, isTrue);
      expect(
        harness.monetization.balanceMinor(ZfaContext.root()).valueOrNull,
        2500,
      );

      final second = (await harness.flow.run(
        request(giftCard: 'giftcard.25.usd', vip: true),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      )).valueOrNull!;

      expect(second.giftCard?.creditedMinor, 2500);
      expect(second.giftCard?.replayed, isFalse);
      expect(second.vipUnlocked, isTrue);
      expect(
        harness.monetization.balanceMinor(ZfaContext.root()).valueOrNull,
        2500,
      );
    });

    test('A14c a declined 3DS restores the cart and stays resumable', () async {
      final harness = _Harness();
      final declined = await harness.flow.run(
        request(),
        threeDs: ScriptedThreeDsChallenge(
          verdicts: const <ThreeDsVerdict>[ThreeDsVerdict.declined],
        ),
        monetization: harness.monetization,
        context: harness.context,
      );

      expect(declined.errorOrNull?.code, 'three_ds_declined');
      expect(harness.restores, 1);
      expect(harness.orders, isEmpty);
      expect(
        (await harness.journal.pending()).map((record) => record.intentName),
        <String>['checkout.payment'],
      );

      final threeDs = ScriptedThreeDsChallenge();
      final resumed = (await harness.flow.run(
        request(),
        threeDs: threeDs,
        monetization: harness.monetization,
        context: harness.context,
      )).valueOrNull!;

      expect(resumed.order.orderId, 'order-co-1');
      expect(threeDs.challenges, hasLength(1));
    });

    test('U24 beginning checkout locks the cart for the session', () async {
      final harness = _Harness();

      await harness.flow.run(
        request(),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );

      expect(harness.locks, 1);
    });

    test(
      'U25 beginning twice is idempotent on the session, mid-flight too',
      () async {
        final harness = _Harness(failOnCommit: 1);
        final first = await harness.flow.run(
          request(),
          threeDs: ScriptedThreeDsChallenge(),
          monetization: harness.monetization,
          context: harness.context,
        );

        expect(first, isA<Err<CheckoutReceipt, AppFailure>>());
        expect(harness.locks, 1, reason: 'the reserve step locked the cart');

        final second = (await harness.flow.run(
          request(),
          threeDs: ScriptedThreeDsChallenge(),
          monetization: harness.monetization,
          context: harness.context,
        )).valueOrNull!;

        expect(
          harness.locks,
          1,
          reason: 'the resumed begin does not lock the cart again',
        );
        expect(second.session.checkoutId, 'co-1');
        expect(second.resumedSteps, 1, reason: 'the reserve record resumes');
        expect(harness.orders, hasLength(1));
      },
    );

    test('U27 completing with a different key is a typed conflict', () async {
      final harness = _Harness();
      await harness.flow.run(
        request(),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );

      final conflicting = await harness.flow.run(
        CheckoutRequest(
          checkoutId: 'co-1',
          cartId: 'cart-1',
          lines: request().lines,
          total: request().total,
          idempotencyKeyOverride: 'idem-someone-else',
        ),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );

      expect(conflicting, isA<Err<CheckoutReceipt, AppFailure>>());
      expect(conflicting.errorOrNull?.code, 'checkout.idempotency_conflict');
      expect(harness.orders, hasLength(1));
    });

    test(
      'A16 a cancelled checkout aborts typed and restores the cart',
      () async {
        final harness = _Harness(failOnCommit: 2);
        final first = await harness.flow.run(
          request(),
          threeDs: ScriptedThreeDsChallenge(),
          monetization: harness.monetization,
          context: harness.context,
        );

        expect(
          first,
          isA<Err<CheckoutReceipt, AppFailure>>(),
          reason: 'the injected WAL fault interrupts the first run',
        );
        final pending = await harness.journal.pending();
        expect(
          pending.map((record) => record.intentName),
          contains('checkout.payment'),
          reason: 'the WAL holds the payment record uncommitted',
        );
        expect(harness.orders, isEmpty);

        await harness.flow.cancel('co-1');
        expect(harness.restores, 1, reason: 'the cart is unlockable again');

        final after = await harness.flow.run(
          request(),
          threeDs: ScriptedThreeDsChallenge(),
          monetization: harness.monetization,
          context: harness.context,
        );

        expect(after, isA<Err<CheckoutReceipt, AppFailure>>());
        expect(after.errorOrNull?.code, 'checkout_cancelled');
        expect(harness.orders, isEmpty);
      },
    );

    test('A15 a gift card credits once across a resume', () async {
      final harness = _Harness(failOnCommit: 3);
      await harness.flow.run(
        request(giftCard: 'giftcard.25.usd'),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );

      await harness.flow.run(
        request(giftCard: 'giftcard.25.usd'),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );

      expect(harness.purchasePort.purchaseIntents, hasLength(1));
      expect(
        harness.monetization.balanceMinor(ZfaContext.root()).valueOrNull,
        2500,
      );
    });

    test('A14d a 3DS failure is answered typed', () async {
      final harness = _Harness();
      final result = await harness.flow.run(
        request(),
        threeDs: ScriptedThreeDsChallenge(
          failure: AppFailure.network(message: 'bank down'),
        ),
        monetization: harness.monetization,
        context: harness.context,
      );

      expect(result.errorOrNull?.message, 'bank down');
      expect(harness.orders, isEmpty);
    });

    test('A14e a resumed step that fails answers the failure', () async {
      final harness = _Harness();
      await harness.flow.run(
        request(),
        threeDs: ScriptedThreeDsChallenge(
          verdicts: const <ThreeDsVerdict>[ThreeDsVerdict.declined],
        ),
        monetization: harness.monetization,
        context: harness.context,
      );

      final resumed = await harness.flow.run(
        request(),
        threeDs: ScriptedThreeDsChallenge(
          failure: AppFailure.network(message: 'bank down'),
        ),
        monetization: harness.monetization,
        context: harness.context,
      );

      expect(resumed.errorOrNull?.message, 'bank down');
      expect(harness.orders, isEmpty);
    });

    test('A15c a failed gift card purchase fails the grant', () async {
      final harness = _Harness(
        purchasePort: ScriptedPurchasePort(
          failure: PurchaseException.cancelled(),
        ),
      );
      final result = await harness.flow.run(
        request(giftCard: 'giftcard.25.usd'),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );

      expect(result.isErr, isTrue);
      expect(harness.orders, isEmpty);
    });

    test('A13c a thrown typed failure is answered, not propagated', () async {
      final harness = _Harness(failPlaceOrder: true);
      final result = await harness.flow.run(
        request(),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );

      expect(result.errorOrNull?.code, 'order_store_down');
    });

    test('A15b a retried grant redeems the gift card once', () async {
      final harness = _Harness();
      final first = await harness.flow.run(
        request(giftCard: 'giftcard.25.usd', vip: true),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );
      expect(first.errorOrNull?.code, 'vip_required');
      expect(
        harness.monetization.balanceMinor(ZfaContext.root()).valueOrNull,
        2500,
      );

      await harness.monetization.subscribeZuraffaPlus(ZfaContext.root());
      final second = (await harness.flow.run(
        request(giftCard: 'giftcard.25.usd', vip: true),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      )).valueOrNull!;

      expect(second.vipUnlocked, isTrue);
      expect(harness.purchasePort.purchaseIntents, hasLength(1));
      expect(
        harness.monetization.balanceMinor(ZfaContext.root()).valueOrNull,
        2500,
      );
    });

    test('A16 a VIP promo needs the membership to unlock', () async {
      final harness = _Harness();
      final locked = await harness.flow.run(
        request(vip: true),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      );

      expect(locked.errorOrNull?.code, 'vip_required');
      expect(harness.orders, isEmpty);

      await harness.monetization.subscribeZuraffaPlus(ZfaContext.root());
      final unlocked = (await harness.flow.run(
        request(vip: true),
        threeDs: ScriptedThreeDsChallenge(),
        monetization: harness.monetization,
        context: harness.context,
      )).valueOrNull!;

      expect(unlocked.vipUnlocked, isTrue);
      expect(harness.orders, hasLength(1));
    });

    test(
      'A17 a cancelled checkout restores the cart and never resumes',
      () async {
        final harness = _Harness();
        await harness.flow.run(
          request(),
          threeDs: ScriptedThreeDsChallenge(
            verdicts: const <ThreeDsVerdict>[ThreeDsVerdict.declined],
          ),
          monetization: harness.monetization,
          context: harness.context,
        );

        await harness.flow.cancel('co-1');
        expect(harness.restores, 2);

        final again = await harness.flow.run(
          request(),
          threeDs: ScriptedThreeDsChallenge(),
          monetization: harness.monetization,
          context: harness.context,
        );

        expect(again.errorOrNull?.code, 'checkout_cancelled');
        expect(harness.orders, isEmpty);
      },
    );

    test('U22 the 3DS step suspends until the webview verdict', () async {
      final harness = _Harness();
      final threeDs = _DeferredThreeDs();

      final run = harness.flow.run(
        request(),
        threeDs: threeDs,
        monetization: harness.monetization,
        context: harness.context,
      );
      await pumpEventQueue();

      final suspended = await harness.journal.pending();
      expect(
        suspended.map((record) => record.intentName),
        contains('checkout.payment'),
        reason: 'the payment step waits, journaled, for the verdict',
      );

      threeDs.approve();
      final result = await run;
      expect(result.errorOrNull, isNull);
      final receipt = result.valueOrNull!;

      expect(receipt.session.step, 'done');
      expect(await harness.journal.pending(), isEmpty);
    });
  });
}

/// A 3DS port whose verdict the test completes: the webview is still open.
final class _DeferredThreeDs implements ThreeDsChallengePort {
  final Completer<Result<ThreeDsVerdict, AppFailure>> _verdict =
      Completer<Result<ThreeDsVerdict, AppFailure>>();

  @override
  Future<Result<ThreeDsVerdict, AppFailure>> verify(
    ThreeDsChallenge challenge,
  ) => _verdict.future;

  void approve() => _verdict.complete(
    Ok<ThreeDsVerdict, AppFailure>(ThreeDsVerdict.approved),
  );
}
