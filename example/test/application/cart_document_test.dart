import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart' hide ProductVariant;
import 'package:zuraffa_commerce_example/src/application/cart/cart_document.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

void main() {
  ProductVariant variant({
    String sellerId = 'acme-outdoors',
    String sku = 'SKU-001',
    String variantId = 'SKU-001-USD',
    int priceMinor = 12999,
    String currency = 'USD',
  }) => ProductVariant.fromTrusted(
    sellerId: sellerId,
    sku: sku,
    variantId: variantId,
    name: 'Trail Runner (USD)',
    price: ZfaMoney(amountMinor: priceMinor, currencyCode: currency),
    stock: 12,
  );

  /// The full identity key of the default variant.
  final usdKey = CartDocument.variantKeyOf(variant());

  PromotionRule promo({
    String code = 'SAVE10',
    int percentOff = 10,
    int minSubtotalMinor = 0,
  }) => PromotionRule.fromTrusted(
    promoCode: code,
    percentOff: percentOff,
    minSubtotal: ZfaMoney(amountMinor: minSubtotalMinor, currencyCode: 'USD'),
  );

  late CartDocument cart;

  setUp(() {
    cart = CartDocument(
      cartId: 'cart-1',
      marketCode: 'USD',
      catalog: <String, ProductVariant>{
        'SKU-001-USD': variant(),
        'SKU-002-USD': variant(variantId: 'SKU-002-USD', priceMinor: 5000),
      },
      promotions: <String, PromotionRule>{'SAVE10': promo()},
    );
  });

  test('U16 add creates a line at quantity 1', () {
    final line = cart.add(variant()).valueOrNull!;

    expect(line.quantity, 1);
    expect(cart.lines, hasLength(1));
    expect(cart.subtotal.amountMinor, 12999);
  });

  test('U17 add of the same variant increments quantity', () {
    cart.add(variant());
    final again = cart.add(variant()).valueOrNull!;

    expect(again.quantity, 2);
    expect(cart.lines, hasLength(1), reason: 'no duplicate line');
    expect(cart.subtotal.amountMinor, 25998);
  });

  test('U18 quantity 0 removes the line', () {
    cart.add(variant());

    expect(cart.setQuantity(usdKey, 0), isA<Ok<void, AppFailure>>());
    expect(cart.lines, isEmpty);
    expect(cart.subtotal.amountMinor, 0);
  });

  test('a positive quantity updates the line in place', () {
    cart.add(variant());

    expect(cart.setQuantity(usdKey, 3), isA<Ok<void, AppFailure>>());
    expect(cart.lines.single.quantity, 3);
    expect(cart.subtotal.amountMinor, 38997);
  });

  test('U19 a negative quantity is a typed rejection', () {
    cart.add(variant());

    final result = cart.setQuantity(usdKey, -1);

    expect(result, isA<Err<void, AppFailure>>());
    expect(result.errorOrNull?.message, contains('-1'));
    expect(cart.lines.single.quantity, 1, reason: 'the line is unchanged');
  });

  test(
    'A8 quantity 0 removes the line; a negative quantity is rejected typed',
    () {
      cart.add(variant());

      expect(cart.setQuantity(usdKey, -2).errorOrNull, isNotNull);
      expect(cart.lines.single.quantity, 1);
      expect(cart.setQuantity(usdKey, 0), isA<Ok<void, AppFailure>>());
      expect(cart.lines, isEmpty);
    },
  );

  test('U20 a valid promo applies exactly once', () {
    cart.add(variant());

    final first = cart.applyPromo('SAVE10').valueOrNull!;
    final second = cart.applyPromo('SAVE10').valueOrNull!;

    expect(first.amountMinor, 11700);
    expect(second.amountMinor, 11700, reason: 're-apply is a no-op');
    expect(cart.discountMinor, 1299);
    expect(cart.appliedPromo, 'SAVE10');
  });

  test('U21 an invalid promo is typed and leaves the cart unchanged', () {
    cart.add(variant());

    final result = cart.applyPromo('NOPE');

    expect(result, isA<Err<ZfaMoney, AppFailure>>());
    expect(result.errorOrNull?.message, contains('NOPE'));
    expect(cart.appliedPromo, isNull);
    expect(cart.total.amountMinor, cart.subtotal.amountMinor);
  });

  test('A9 a valid promo discounts exactly once; re-apply is a no-op', () {
    cart.add(variant());
    cart.add(variant(variantId: 'SKU-002-USD', priceMinor: 5000));

    cart.applyPromo('SAVE10');
    final afterFirst = cart.total.amountMinor;
    cart.applyPromo('SAVE10');

    expect(cart.subtotal.amountMinor, 17999);
    expect(afterFirst, 16200);
    expect(cart.total.amountMinor, afterFirst);
  });

  test(
    'A10 an invalid promo leaves the cart unchanged with a typed failure',
    () {
      cart.add(variant());

      final result = cart.applyPromo('BOGUS');

      expect(result.errorOrNull, isA<AppFailure>());
      expect(cart.total.amountMinor, 12999);
      expect(cart.appliedPromo, isNull);
    },
  );

  test('U22 cart total equals the sum of its lines in the market currency', () {
    cart.add(variant());
    cart.add(variant());
    cart.add(variant(variantId: 'SKU-002-USD', priceMinor: 5000));

    final expected = cart.lines.fold<int>(
      0,
      (sum, line) => sum + line.lineTotalMinor,
    );

    expect(cart.subtotal.amountMinor, expected);
    expect(cart.subtotal.currencyCode, 'USD');
    expect(cart.total.currencyCode, 'USD');
  });

  test('setting an unknown line is a typed notFound', () {
    final result = cart.setQuantity('missing', 2);

    expect(result.errorOrNull?.code, 'notFound');
  });

  test('a promo below its minimum subtotal is a typed rejection', () {
    final gated = CartDocument(
      cartId: 'cart-1',
      marketCode: 'USD',
      catalog: <String, ProductVariant>{'SKU-001-USD': variant()},
      promotions: <String, PromotionRule>{
        'BIG': promo(code: 'BIG', percentOff: 50, minSubtotalMinor: 20000),
      },
    );
    gated.add(variant());

    final result = gated.applyPromo('BIG');

    expect(result, isA<Err<ZfaMoney, AppFailure>>());
    expect(result.errorOrNull?.message, contains('BIG'));
    expect(gated.appliedPromo, isNull);
  });

  test('U23 a line whose variant disappeared degrades to unavailable', () {
    cart.add(variant());

    cart.updateCatalog(const <String, ProductVariant>{});

    final line = cart.lines.single;
    expect(line.available, isFalse);
    expect(line.quantity, 1);
    expect(line.unitPrice.amountMinor, 12999);
    expect(cart.subtotal.amountMinor, 12999, reason: 'no crash, no loss');
  });

  test('the line identity is the full variant identity, not the variantId', () {
    final base = variant(priceMinor: 1000);
    final otherSeller = variant(sellerId: 'other-seller', priceMinor: 2000);
    final otherSku = variant(sku: 'SKU-777', priceMinor: 3000);

    for (final v in <ProductVariant>[base, otherSeller, otherSku]) {
      cart.add(v);
    }

    expect(cart.lines.map((line) => line.variantKey), <String>[
      CartDocument.variantKeyOf(base),
      CartDocument.variantKeyOf(otherSeller),
      CartDocument.variantKeyOf(otherSku),
    ], reason: 'a shared variantId must not collapse seller or sku');
    expect(cart.lines.map((line) => line.unitPrice.amountMinor), <int>[
      1000,
      2000,
      3000,
    ], reason: 'the second add keeps its own price instead of overwriting');
    expect(cart.subtotal.amountMinor, 6000);
  });

  test('adding a variant priced in another currency is a typed boundary '
      'failure', () {
    final result = cart.add(variant(currency: 'TRY'));

    expect(result, isA<Err<CartLine, AppFailure>>());
    expect(result.errorOrNull?.code, 'cart.currency');
    expect(cart.lines, isEmpty, reason: 'the mismatched line is not added');
  });

  test('a promo is dropped when the cart shrinks below its minimum', () {
    final gated = CartDocument(
      cartId: 'cart-1',
      marketCode: 'USD',
      catalog: <String, ProductVariant>{'SKU-001-USD': variant()},
      promotions: <String, PromotionRule>{
        'BIG': promo(code: 'BIG', percentOff: 50, minSubtotalMinor: 20000),
      },
    );
    gated.add(variant(priceMinor: 20000));
    expect(gated.applyPromo('BIG'), isA<Ok<ZfaMoney, AppFailure>>());
    expect(gated.discountMinor, 10000);

    gated.setQuantity(usdKey, 1);
    expect(gated.appliedPromo, 'BIG', reason: 'the minimum still holds');

    gated.setQuantity(usdKey, 0);

    expect(gated.appliedPromo, isNull, reason: 'the minimum no longer holds');
    expect(gated.discountMinor, 0);
    expect(gated.total.amountMinor, gated.subtotal.amountMinor);
  });
}
