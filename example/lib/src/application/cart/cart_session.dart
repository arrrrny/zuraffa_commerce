import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant;

import '../../domain/domain.dart';
import '../../infrastructure/storage/checkout_journal.dart';
import '../../infrastructure/vendure/fake_catalog.dart';
import '../../presentation/checkout/dialog_three_ds_challenge.dart';
import '../checkout/checkout_flow.dart';
import '../checkout/monetization.dart';

/// The cart's state and checkout orchestration, lifted out of the tab shell so
/// the shell stays a composition root.
///
/// Owns the lines, the in-flight checkout, the placed orders, the return
/// claims, the last gift-card credit, the Plus promo unlock and the
/// redeem/apply toggles. [total] and [lineLabel] are market-aware: callers pass
/// the active market's currency code.
class CartSession {
  CartSession({
    required this.monetization,
    required this.ctx,
    ZfaWalJournal? journal,
  }) : _journal = journal ?? ZfaWalJournal(InMemoryJournalStorage());

  final MonetizationService monetization;
  final ZfaContext ctx;
  final ZfaWalJournal _journal;

  late final CheckoutFlow _checkoutFlow = CheckoutFlow(
    journal: CheckoutJournal(journal: _journal, completed: <String>{}),
    placeOrder: placeOrder,
    lockCart: () {},
    restoreCart: () {},
    now: DateTime.now,
  );

  final List<CartLine> lines = <CartLine>[];
  CheckoutSession? checkout;
  bool checkoutRunning = false;
  int checkoutSeq = 0;

  /// The failure of the last checkout attempt, for the shell's snackbar; null
  /// on success or before the first attempt.
  AppFailure? lastFailure;
  final List<Order> orders = <Order>[];
  final List<ReturnClaim> claims = <ReturnClaim>[];
  GiftCardRedemption? lastGiftCard;
  bool vipUnlocked = false;
  bool redeemGiftCard = false;
  bool applyVipPromo = false;

  void add(StoreProduct product, String currencyCode) {
    final variants = FakeCatalog.variants()
        .where((candidate) => candidate.sku == product.sku)
        .toList();
    final variant = variants.firstWhere(
      (candidate) => candidate.price.currencyCode == currencyCode,
      orElse: () => variants.first,
    );
    if (variant.stock <= 0) return;
    final index = lines.indexWhere(
      (line) => line.variantKey == variant.variantId,
    );
    if (index < 0) {
      lines.add(
        CartLine.fromTrusted(
          cartId: 'cart-1',
          variantKey: variant.variantId,
          quantity: 1,
          unitPrice: variant.price,
        ),
      );
    } else {
      lines[index] = lines[index].copyWith(quantity: lines[index].quantity + 1);
    }
  }

  void decrement(String variantKey) {
    final index = lines.indexWhere((line) => line.variantKey == variantKey);
    if (index < 0) return;
    final line = lines[index];
    if (line.quantity <= 1) {
      lines.removeAt(index);
    } else {
      lines[index] = line.copyWith(quantity: line.quantity - 1);
    }
  }

  ZfaMoney total(String currencyCode) {
    final subtotals = <ZfaMoney>[
      for (final line in lines) lineSubtotal(line, currencyCode),
    ];
    final currencies = <String>{
      for (final subtotal in subtotals) subtotal.currencyCode,
    };
    return ZfaMoney(
      amountMinor: subtotals.fold(
        0,
        (sum, subtotal) => sum + subtotal.amountMinor,
      ),
      currencyCode: currencies.length == 1 ? currencies.single : currencyCode,
    );
  }

  /// [line]'s subtotal in [currencyCode], or in the line's own currency when
  /// the market has no seeded price (e.g. ILS from the 176-row matrix).
  ZfaMoney lineSubtotal(CartLine line, String currencyCode) {
    final marketMinor = FakeCatalog.priceMinorByCurrency[currencyCode];
    return marketMinor == null
        ? ZfaMoney(
            amountMinor: line.unitPrice.amountMinor * line.quantity,
            currencyCode: line.unitPrice.currencyCode,
          )
        : ZfaMoney(
            amountMinor: marketMinor * line.quantity,
            currencyCode: currencyCode,
          );
  }

  String lineLabel(CartLine line, String currencyCode) {
    final subtotal = lineSubtotal(line, currencyCode);
    return '${subtotal.amountMinor} ${subtotal.currencyCode}';
  }

  Order placeOrder({
    required String orderId,
    required String checkoutId,
    required ZfaMoney total,
    required DateTime placedAt,
  }) {
    final order = Order.fromTrusted(
      orderId: orderId,
      checkoutId: checkoutId,
      total: total,
      status: 'placed',
      placedAt: placedAt,
    );
    orders
      ..removeWhere((existing) => existing.orderId == orderId)
      ..add(order);
    return order;
  }

  Future<void> beginCheckout(String currencyCode, BuildContext context) async {
    if (lines.isEmpty || checkoutRunning) return;
    checkoutRunning = true;
    lastFailure = null;
    // A monotonic sequence, not the order count: a cancelled checkout places
    // no order, but its committed cancel record must never be re-addressed by
    // the next checkout. A retry of the in-flight checkout keeps its id.
    final checkoutId = checkout?.checkoutId ?? 'co-${++checkoutSeq}';
    checkout =
        checkout ??
        CheckoutSession.fromTrusted(
          checkoutId: checkoutId,
          cartId: 'cart-1',
          step: 'reserve',
          idempotencyKey: 'idem-$checkoutId',
          paymentRef: null,
        );
    try {
      final result = await _checkoutFlow.run(
        CheckoutRequest(
          checkoutId: checkoutId,
          cartId: 'cart-1',
          lines: List<CartLine>.of(lines),
          total: total(currencyCode),
          giftCardProductId: redeemGiftCard
              ? MonetizationService.giftCardProductId
              : null,
          applyVipPromo: applyVipPromo,
        ),
        threeDs: DialogThreeDsChallenge(context),
        monetization: monetization,
        context: ctx,
      );
      if (!context.mounted) return;
      switch (result) {
        case Ok(:final value):
          checkout = null;
          lines.clear();
          lastGiftCard = value.giftCard;
          vipUnlocked = value.vipUnlocked;
        case Err(:final failure):
          lastFailure = failure;
          checkout = checkout?.copyWith(step: 'payment');
      }
    } finally {
      checkoutRunning = false;
    }
  }

  Future<void> cancelCheckout() async {
    // Cancel must not close the journal under an in-flight run: the run would
    // still place its order and clear the cart after the cancel.
    if (checkoutRunning) return;
    final session = checkout;
    if (session == null) return;
    await _checkoutFlow.cancel(session.checkoutId);
    checkout = null;
    checkoutRunning = false;
  }

  void returnClaim() {
    if (orders.isEmpty) return;
    claims.add(
      ReturnClaim.fromTrusted(
        orderId: orders.last.orderId,
        claimId: 'claim-${claims.length + 1}',
        reason: 'size',
        status: 'submitted',
      ),
    );
  }
}
