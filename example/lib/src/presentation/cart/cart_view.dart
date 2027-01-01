import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant;

import '../../domain/domain.dart';
import '../../application/checkout/monetization.dart';

/// The Cart tab body, presentational: every value arrives as a parameter and
/// every action as a callback, so the shell owns the cart session and the
/// rebuild. The layout, the checkout banner and the redeem/apply toggles are
/// the ones the shell rendered inline before the decomposition.
class CartView extends StatelessWidget {
  const CartView({
    super.key,
    required this.lines,
    required this.total,
    required this.lineLabel,
    required this.checkout,
    required this.checkoutRunning,
    required this.lastGiftCard,
    required this.vipUnlocked,
    required this.orders,
    required this.claims,
    required this.redeemGiftCard,
    required this.applyVipPromo,
    required this.onDecrement,
    required this.onBeginCheckout,
    required this.onCancelCheckout,
    required this.onReturnClaim,
    required this.onChangedRedeemGiftCard,
    required this.onChangedApplyVipPromo,
    required this.emptyCartText,
    required this.beginCheckoutText,
  });

  final List<CartLine> lines;
  final ZfaMoney total;
  final String Function(CartLine line) lineLabel;
  final CheckoutSession? checkout;
  final bool checkoutRunning;
  final GiftCardRedemption? lastGiftCard;
  final bool vipUnlocked;
  final List<Order> orders;
  final List<ReturnClaim> claims;
  final bool redeemGiftCard;
  final bool applyVipPromo;
  final ValueChanged<String> onDecrement;
  final VoidCallback onBeginCheckout;
  final VoidCallback onCancelCheckout;
  final VoidCallback onReturnClaim;
  final ValueChanged<bool> onChangedRedeemGiftCard;
  final ValueChanged<bool> onChangedApplyVipPromo;
  final String emptyCartText;
  final String beginCheckoutText;

  @override
  Widget build(BuildContext context) {
    final locked = checkoutRunning || checkout != null;
    return Column(
      children: <Widget>[
        Expanded(
          child: lines.isEmpty
              ? Center(child: Text(emptyCartText))
              : ListView(
                  children: <Widget>[
                    for (final line in lines)
                      ListTile(
                        title: Text(line.variantKey),
                        subtitle: Text('x${line.quantity}'),
                        trailing: Text(lineLabel(line)),
                        onTap: locked
                            ? null
                            : () => onDecrement(line.variantKey),
                      ),
                  ],
                ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: <Widget>[
              Text('Total: ${total.amountMinor} ${total.currencyCode}'),
              if (checkout != null) ...<Widget>[
                Text('Checkout: ${checkout!.step} · WAL-backed'),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    TextButton(
                      onPressed: checkoutRunning ? null : onBeginCheckout,
                      child: const Text('Retry checkout'),
                    ),
                    TextButton(
                      onPressed: checkoutRunning ? null : onCancelCheckout,
                      child: const Text('Cancel checkout'),
                    ),
                  ],
                ),
              ] else
                TextButton(
                  onPressed: lines.isEmpty ? null : onBeginCheckout,
                  child: Text(beginCheckoutText),
                ),
              SwitchListTile(
                dense: true,
                title: const Text('Redeem gift card in checkout'),
                value: redeemGiftCard,
                onChanged: onChangedRedeemGiftCard,
              ),
              SwitchListTile(
                dense: true,
                title: const Text('Apply Zuraffa Plus promo'),
                value: applyVipPromo,
                onChanged: onChangedApplyVipPromo,
              ),
              if (lastGiftCard case final gift?)
                Text(
                  'Gift card ${gift.entitlementId}: '
                  '${gift.creditedMinor} credited'
                  '${gift.replayed ? ' (replay)' : ''}',
                ),
              if (vipUnlocked) const Text('Zuraffa Plus promo unlocked'),
              if (orders.isNotEmpty)
                Text(
                  'Last order: ${orders.last.orderId} '
                  '${orders.last.total.amountMinor} '
                  '${orders.last.total.currencyCode}',
                ),
              if (orders.isNotEmpty)
                TextButton(
                  onPressed: onReturnClaim,
                  child: const Text('Return claim'),
                ),
              if (claims.isNotEmpty)
                Text('Claim ${claims.last.claimId} submitted'),
            ],
          ),
        ),
      ],
    );
  }
}
