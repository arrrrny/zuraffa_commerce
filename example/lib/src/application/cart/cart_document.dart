import 'package:zuraffa_commerce/commerce.dart' hide ProductVariant;

import '../../domain/domain.dart';

/// One cart line as the UI reads it: the stored line plus whether its variant
/// still exists in the catalog.
final class CartLineView {
  const CartLineView({
    required this.variantKey,
    required this.quantity,
    required this.unitPrice,
    required this.available,
  });

  final String variantKey;
  final int quantity;
  final ZfaMoney unitPrice;

  /// False when the variant was deleted from the catalog after it was added:
  /// the line still renders (with its last known price) instead of crashing.
  final bool available;

  /// The line total in minor units.
  int get lineTotalMinor => unitPrice.amountMinor * quantity;
}

/// The mutable cart document of the example storefront.
///
/// It owns line identity (one line per variant identity), the quantity rules
/// (0 removes, a negative quantity is rejected typed), the market total and
/// the one-shot promo application. Money stays in exact minor units of
/// [marketCode] throughout (FR-002, FR-005, FR-007, FR-008).
///
/// A reference slice for the example: it is exercised by the cart tests and
/// documents the intended cart boundary; the storefront UI does not import it
/// yet.
final class CartDocument {
  CartDocument({
    required this.cartId,
    required this.marketCode,
    required Map<String, ProductVariant> catalog,
    Map<String, PromotionRule> promotions = const <String, PromotionRule>{},
  }) : _catalog = _byIdentity(catalog),
       promotions = Map<String, PromotionRule>.unmodifiable(promotions);

  /// The full identity of a variant: its principal key
  /// `(sellerId, sku, variantId)`. Two variants sharing a `variantId` under
  /// different sellers or SKUs are distinct lines.
  static String variantKeyOf(ProductVariant variant) =>
      '${variant.sellerId}/${variant.sku}/${variant.variantId}';

  static Map<String, ProductVariant> _byIdentity(
    Map<String, ProductVariant> catalog,
  ) => <String, ProductVariant>{
    for (final variant in catalog.values) variantKeyOf(variant): variant,
  };

  final String cartId;

  /// The currency the cart prices in; every total is stamped with it.
  final String marketCode;

  /// The promo rules this cart can apply, by code.
  final Map<String, PromotionRule> promotions;

  Map<String, ProductVariant> _catalog;
  final Map<String, CartLine> _lines = <String, CartLine>{};
  String? _appliedPromo;

  /// Replaces the variant catalog, e.g. after a refresh that deleted a SKU.
  void updateCatalog(Map<String, ProductVariant> catalog) =>
      _catalog = _byIdentity(catalog);

  /// The lines in insertion order, each flagged available or not.
  List<CartLineView> get lines => <CartLineView>[
    for (final line in _lines.values)
      CartLineView(
        variantKey: line.variantKey,
        quantity: line.quantity,
        unitPrice: line.unitPrice,
        available: _catalog.containsKey(line.variantKey),
      ),
  ];

  /// The promo code applied to this cart, if any.
  String? get appliedPromo => _appliedPromo;

  /// The sum of every line in minor units.
  int get subtotalMinor => _lines.values.fold<int>(
    0,
    (sum, line) => sum + line.unitPrice.amountMinor * line.quantity,
  );

  /// The line sum in the market currency.
  ZfaMoney get subtotal =>
      ZfaMoney(amountMinor: subtotalMinor, currencyCode: marketCode);

  /// The discount of the applied promo in minor units (0 when none is).
  ///
  /// A promo whose minimum is no longer met by the current subtotal discounts
  /// nothing: shrinking the cart after applying must not keep the discount.
  int get discountMinor {
    final code = _appliedPromo;
    if (code == null) return 0;
    final rule = promotions[code]!;
    if (subtotalMinor < rule.minSubtotal.amountMinor) return 0;
    return subtotalMinor * rule.percentOff ~/ 100;
  }

  /// Drops an applied promo whose minimum the current subtotal no longer
  /// meets, so [appliedPromo] does not outlive its eligibility.
  void _revalidatePromo() {
    final code = _appliedPromo;
    if (code == null) return;
    final rule = promotions[code];
    if (rule == null || subtotalMinor < rule.minSubtotal.amountMinor) {
      _appliedPromo = null;
    }
  }

  /// The payable total: subtotal minus the applied discount, once.
  ZfaMoney get total => ZfaMoney(
    amountMinor: subtotalMinor - discountMinor,
    currencyCode: marketCode,
  );

  /// Adds one unit of [variant], creating its line or incrementing it.
  ///
  /// A variant priced in another currency than [marketCode] is a typed
  /// boundary failure: the cart never mixes minor units of two currencies.
  Result<CartLine, AppFailure> add(ProductVariant variant) {
    final key = variantKeyOf(variant);
    if (variant.price.currencyCode != marketCode) {
      return Err<CartLine, AppFailure>(
        AppFailure.boundaryViolation(
          message:
              'variant $key prices in ${variant.price.currencyCode}, '
              'not $marketCode',
          code: 'cart.currency',
          violations: const <FieldViolation>[],
        ),
      );
    }
    final current = _lines[key];
    final next = CartLine.fromTrusted(
      cartId: cartId,
      variantKey: key,
      quantity: (current?.quantity ?? 0) + 1,
      unitPrice: variant.price,
    );
    _lines[key] = next;
    return Ok<CartLine, AppFailure>(next);
  }

  /// Sets a line's quantity: 0 removes it, a negative value is rejected.
  ///
  /// [variantKey] is the full variant identity ([variantKeyOf]).
  Result<void, AppFailure> setQuantity(String variantKey, int quantity) {
    if (quantity < 0) {
      return Err<void, AppFailure>(
        AppFailure.boundaryViolation(
          message: 'quantity must not be negative: $quantity',
          code: 'cart.quantity',
          violations: const <FieldViolation>[],
        ),
      );
    }
    if (quantity == 0) {
      _lines.remove(variantKey);
      _revalidatePromo();
      return const Ok<void, AppFailure>(null);
    }
    final current = _lines[variantKey];
    if (current == null) {
      return Err<void, AppFailure>(
        AppFailure.notFound(
          message: 'no cart line for $variantKey',
          code: 'notFound',
        ),
      );
    }
    _lines[variantKey] = current.copyWith(quantity: quantity);
    _revalidatePromo();
    return const Ok<void, AppFailure>(null);
  }

  /// Applies [code] once: a re-apply of the same code is a no-op.
  ///
  /// An unknown code, or one whose minimum subtotal is not met, is a typed
  /// failure that leaves the cart untouched.
  Result<ZfaMoney, AppFailure> applyPromo(String code) {
    if (_appliedPromo == code) return Ok<ZfaMoney, AppFailure>(total);
    final rule = promotions[code];
    if (rule == null) {
      return Err<ZfaMoney, AppFailure>(
        AppFailure.boundaryViolation(
          message: 'unknown promo code: $code',
          code: 'promo.unknown',
          violations: const <FieldViolation>[],
        ),
      );
    }
    if (subtotalMinor < rule.minSubtotal.amountMinor) {
      return Err<ZfaMoney, AppFailure>(
        AppFailure.boundaryViolation(
          message:
              'promo $code needs a minimum subtotal of '
              '${rule.minSubtotal.amountMinor}',
          code: 'promo.minimum',
          violations: const <FieldViolation>[],
        ),
      );
    }
    _appliedPromo = code;
    return Ok<ZfaMoney, AppFailure>(total);
  }
}
