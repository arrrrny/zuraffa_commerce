import 'package:zuraffa_commerce/commerce.dart' hide Product;
import 'package:zuraffa_commerce/plugins.dart'
    show
        InMemorySubscriptionStore,
        MockPurchaseStore,
        Product,
        PurchaseIntent,
        PurchaseRequest,
        PurchaseService,
        PurchaseStatus,
        StoreApiPurchasePort,
        StoreProduct,
        SubscriptionService;

/// The outcome of redeeming one gift card.
final class GiftCardRedemption {
  const GiftCardRedemption({
    required this.entitlementId,
    required this.creditedMinor,
    required this.replayed,
  });

  /// The purchase entitlement the card granted.
  final String entitlementId;

  /// The store credit this call added; 0 on a replay.
  final int creditedMinor;

  /// Whether the card had already been redeemed: its credit is not added
  /// twice.
  final bool replayed;
}

/// Redeems gift cards through purchase entitlements and enforces the
/// Zuraffa Plus gate over subscription state.
///
/// The two fleet services are injected, so the example runs on their
/// mock-first adapters and a device swaps in the platform stores with no
/// change here.
final class MonetizationService {
  MonetizationService({
    required this.purchases,
    required this.subscriptions,
    required this.userId,
    Map<String, int> giftCardValues = defaultGiftCardValues,
  }) : _giftCardValues = Map<String, int>.of(giftCardValues);

  /// The store id of the Zuraffa Plus membership.
  static const String zuraffaPlusProductId = 'zuraffa.plus.monthly';

  /// The store id of the demo gift card.
  static const String giftCardProductId = 'giftcard.25.usd';

  /// The mock-first composition the example app runs: the purchase and
  /// subscription packages' scriptable stores, so every flow is offline and
  /// deterministic. A device swaps the stores, not this API.
  static Result<MonetizationService, AppFailure> demo({
    String userId = 'cust-1',
    required ZfaContext context,
  }) => Ok(
    MonetizationService(
      purchases: PurchaseService(
        port: StoreApiPurchasePort(
          store: MockPurchaseStore(
            catalog: const <StoreProduct>[
              StoreProduct(
                id: giftCardProductId,
                title: 'Gift card \$25',
                description: 'Store credit',
                priceMicros: 2500000,
                currency: 'USD',
              ),
            ],
          ),
        ),
      ),
      subscriptions: SubscriptionService(
        store: InMemorySubscriptionStore(
          products: <Product>[
            Product.fromTrusted(
              id: 'plus-entitlement',
              storeId: zuraffaPlusProductId,
              title: 'Zuraffa Plus',
              description: 'VIP membership',
              priceMicros: 9990000,
              currency: 'USD',
              period: 'P1M',
            ),
          ],
        ),
      ),
      userId: userId,
    ),
  );

  /// The store credit each demo gift card is worth, in minor units.
  static const Map<String, int> defaultGiftCardValues = <String, int>{
    'giftcard.25.usd': 2500,
    'giftcard.50.usd': 5000,
  };

  final PurchaseService purchases;
  final SubscriptionService subscriptions;
  final String userId;
  final Map<String, int> _giftCardValues;

  /// The credit ledger, keyed by store transaction: the idempotency record
  /// that makes a replayed transaction credit nothing.
  final Map<String, int> _credited = <String, int>{};

  /// The redemptions already granted, keyed by the caller's idempotency key
  /// (the checkout's WAL record id), so a retried step redeems nothing.
  final Map<String, GiftCardRedemption> _redeemedByKey =
      <String, GiftCardRedemption>{};

  /// Total store credit granted so far, in minor units.
  ///
  /// [context] is optional until this in-memory read observes cancellation or
  /// telemetry; a caller may still pass its context.
  Result<int, AppFailure> balanceMinor([ZfaContext? context]) =>
      Ok(_credited.values.fold(0, (sum, value) => sum + value));

  /// Buys [productId] as a gift card and credits it once.
  ///
  /// The store transaction id is the idempotency key: a second redemption of
  /// the same transaction answers [GiftCardRedemption.replayed] with a zero
  /// credit instead of crediting again.
  Future<Result<GiftCardRedemption, AppFailure>> redeemGiftCard(
    String productId, {
    String? idempotencyKey,
    required ZfaContext context,
  }) async {
    final previous = idempotencyKey == null
        ? null
        : _redeemedByKey[idempotencyKey];
    if (previous != null) {
      return Ok(
        GiftCardRedemption(
          entitlementId: previous.entitlementId,
          creditedMinor: 0,
          replayed: true,
        ),
      );
    }
    final purchased = await purchases.purchase(
      PurchaseIntent(productId: productId, appAccountId: userId),
      context,
    );
    switch (purchased) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        if (value.status != PurchaseStatus.purchased &&
            value.status != PurchaseStatus.restored) {
          return Err(
            AppFailure.cancelled(
              message:
                  'The gift card purchase did not complete '
                  '(${value.status.name}).',
              code: 'gift_card_not_purchased',
            ),
          );
        }
        await purchases.finish(value.transactionId, context);
        final previous = _credited[value.transactionId];
        if (previous != null) {
          return Ok(
            GiftCardRedemption(
              entitlementId: 'gift-${value.transactionId}',
              creditedMinor: 0,
              replayed: true,
            ),
          );
        }
        final credit = _giftCardValues[productId] ?? 0;
        _credited[value.transactionId] = credit;
        final redemption = GiftCardRedemption(
          entitlementId: 'gift-${value.transactionId}',
          creditedMinor: credit,
          replayed: false,
        );
        if (idempotencyKey != null) _redeemedByKey[idempotencyKey] = redemption;
        return Ok(redemption);
    }
  }

  /// The redemption this instance already granted for [idempotencyKey], or
  /// null: what a resumed grant restores into its receipt.
  ///
  /// [context] is optional until this in-memory read observes cancellation or
  /// telemetry; a caller may still pass its context.
  Result<GiftCardRedemption?, AppFailure> redemptionFor(
    String idempotencyKey, [
    ZfaContext? context,
  ]) => Ok(_redeemedByKey[idempotencyKey]);

  /// Buys (or restores) the Zuraffa Plus membership.
  Future<Result<void, AppFailure>> subscribeZuraffaPlus(
    ZfaContext context,
  ) async {
    final purchased = await subscriptions.purchase(
      PurchaseRequest(
        productId: zuraffaPlusProductId,
        appAccountUserId: userId,
      ),
      context,
    );
    switch (purchased) {
      case Err(:final failure):
        return Err(failure);
      case Ok(:final value):
        await subscriptions.finishPurchase(value, context);
        return const Ok<void, AppFailure>(null);
    }
  }

  /// Whether [userId] currently holds Zuraffa Plus, or the store's failure.
  ///
  /// The policy gate reads this answer, so a failing entitlement lookup is
  /// never mistaken for a missing membership.
  Future<Result<bool, AppFailure>> plusStatus(ZfaContext context) =>
      subscriptions.hasEntitlement(
        userId,
        zuraffaPlusProductId,
        context: context,
      );

  /// Whether [userId] currently holds Zuraffa Plus, folded for display: a
  /// store failure reads as not active. Where the answer decides something
  /// (the VIP gate), use [plusStatus] instead.
  Future<Result<bool, AppFailure>> hasZuraffaPlus(ZfaContext context) async =>
      Ok((await plusStatus(context)).valueOrNull ?? false);

  /// The VIP policy gate: `Ok` when the promo is unlocked, the store's failure
  /// when the membership could not be read, and a typed `policyDenied` only
  /// when the membership is definitively missing.
  Future<Result<void, AppFailure>> requireZuraffaPlus(
    ZfaContext context,
  ) async {
    switch (await plusStatus(context)) {
      case Err(:final failure):
        return Err(failure);
      case Ok(value: true):
        return const Ok<void, AppFailure>(null);
      case Ok():
        return Err(
          AppFailure.policyDenied(
            message: 'Zuraffa Plus members only.',
            code: 'vip_required',
          ),
        );
    }
  }
}

/// Unwraps the demo composition where a widget builds it.
///
/// [MonetizationService.demo] answers `Ok` by construction, but the Service
/// boundary returns a [Result]: an `Err` at this root is a programming error,
/// so it becomes a [StateError] instead of a silent null. Both arms are pinned
/// by `monetization_test.dart`.
MonetizationService monetizationFrom(
  Result<MonetizationService, AppFailure> result,
) => switch (result) {
  Ok(:final value) => value,
  Err(:final failure) => throw StateError('demo() failed: $failure'),
};
