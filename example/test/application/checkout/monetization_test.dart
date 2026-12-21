import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart'
    show AppFailure, Err, ZfaContext;
import 'package:zuraffa_commerce/plugins.dart'
    show
        InMemorySubscriptionStore,
        Product,
        PurchaseException,
        PurchaseOutcome,
        PurchasePort,
        PurchaseService,
        PurchaseStatus,
        ScriptedPurchasePort,
        SubscriptionException,
        SubscriptionService;
import 'package:zuraffa_commerce_example/src/application/checkout/monetization.dart';

void main() {
  final ctx = ZfaContext.root();
  const giftCardOutcome = PurchaseOutcome(
    transactionId: 'tx-gift-1',
    productId: 'giftcard.25.usd',
    status: PurchaseStatus.purchased,
    purchasedAt: 1700000000000,
  );

  InMemorySubscriptionStore subscriptionStore() => InMemorySubscriptionStore(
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

  MonetizationService monetization({
    PurchasePort? port,
    InMemorySubscriptionStore? store,
  }) => MonetizationService(
    purchases: PurchaseService(
      port: port ?? ScriptedPurchasePort(outcome: giftCardOutcome),
    ),
    subscriptions: SubscriptionService(
      store: store ?? subscriptionStore(),
      now: () => 1700000000000,
    ),
    userId: 'cust-1',
  );

  group('gift cards', () {
    test('A15 a gift card credits its value once', () async {
      final service = monetization();

      final first = (await service.redeemGiftCard(
        'giftcard.25.usd',
        context: ctx,
      )).valueOrNull;
      expect(first?.creditedMinor, 2500);
      expect(first?.replayed, isFalse);
      expect(service.balanceMinor(ctx).valueOrNull, 2500);

      final second = (await service.redeemGiftCard(
        'giftcard.25.usd',
        context: ctx,
      )).valueOrNull;
      expect(second?.entitlementId, first?.entitlementId);
      expect(second?.creditedMinor, 0);
      expect(second?.replayed, isTrue);
      expect(service.balanceMinor(ctx).valueOrNull, 2500);
    });

    test('A15b a cancelled purchase credits nothing', () async {
      final service = monetization(
        port: ScriptedPurchasePort(failure: PurchaseException.cancelled()),
      );

      final result = await service.redeemGiftCard(
        'giftcard.25.usd',
        context: ctx,
      );

      expect(result.isErr, isTrue);
      expect(service.balanceMinor(ctx).valueOrNull, 0);
    });

    test('A15c a pending purchase does not credit', () async {
      final service = monetization(
        port: ScriptedPurchasePort(
          outcome: const PurchaseOutcome(
            transactionId: 'tx-pending',
            productId: 'giftcard.25.usd',
            status: PurchaseStatus.pending,
            purchasedAt: 1700000000000,
          ),
        ),
      );

      final result = await service.redeemGiftCard(
        'giftcard.25.usd',
        context: ctx,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'gift_card_not_purchased');
      expect(service.balanceMinor(ctx).valueOrNull, 0);
    });
  });

  group('demo composition', () {
    test('demo composes the mock-first service under a context', () {
      final result = MonetizationService.demo(context: ZfaContext.root());

      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.userId, 'cust-1');
    });
  });

  group('Zuraffa Plus', () {
    test('A16 the VIP promo is locked without a subscription', () async {
      final service = monetization();

      expect((await service.hasZuraffaPlus(ctx)).valueOrNull, isFalse);
      final gate = await service.requireZuraffaPlus(ctx);

      expect(gate.isErr, isTrue);
      expect(gate.errorOrNull?.code, 'vip_required');
    });

    test('A16c a failed subscription purchase is answered typed', () async {
      final store = subscriptionStore()
        ..setNextError(SubscriptionException.storeUnavailable('down'));
      final service = monetization(store: store);

      final result = await service.subscribeZuraffaPlus(ctx);

      expect(result.isErr, isTrue);
      expect((await service.hasZuraffaPlus(ctx)).valueOrNull, isFalse);
    });

    test('A16d a lookup failure is not a membership denial', () async {
      final service = MonetizationService(
        purchases: PurchaseService(
          port: ScriptedPurchasePort(outcome: giftCardOutcome),
        ),
        subscriptions: SubscriptionService(
          store: subscriptionStore(),
          now: () => 1700000000000,
        ),
        userId: 'cust-1',
      );
      // A context already past its deadline: the entitlement lookup aborts
      // instead of answering a membership.
      final deadlineCtx = ZfaContext.root(
        traceId: 'test',
        deadline: DateTime.now().subtract(const Duration(minutes: 1)),
      );

      final gate = await service.requireZuraffaPlus(deadlineCtx);

      expect(gate.isErr, isTrue);
      expect(gate.errorOrNull?.code, isNot('vip_required'));
      expect(gate.errorOrNull?.message, 'Deadline exceeded');
    });

    test('A16b subscribing unlocks the VIP promo', () async {
      final service = monetization();

      final subscribed = await service.subscribeZuraffaPlus(ctx);
      expect(subscribed.isOk, isTrue);

      expect((await service.hasZuraffaPlus(ctx)).valueOrNull, isTrue);
      expect((await service.requireZuraffaPlus(ctx)).isOk, isTrue);
    });
  });

  group('demo composition', () {
    test('unwraps Ok into the demo service', () {
      expect(
        monetizationFrom(MonetizationService.demo(context: ctx)),
        isA<MonetizationService>(),
      );
    });

    test('an Err is a StateError at the composition root, never a null', () {
      expect(
        () => monetizationFrom(
          Err(AppFailure.cancelled(message: 'the demo store is unavailable')),
        ),
        throwsStateError,
      );
    });
  });
}
