import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant;
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

void main() {
  final at = DateTime.utc(2026, 12, 17, 12);
  const money = ZfaMoney(amountMinor: 12999, currencyCode: 'USD');

  /// Equality is keyed on the principal key only: same key => equal (equal
  /// hash); a differing key component => unequal.
  void pinsKey<T>(
    String name, {
    required T Function(String a) build,
    required List<String> keyParts,
  }) {
    test('$name identity keys on (${keyParts.join(', ')})', () {
      expect(build(keyParts.first), build(keyParts.first));
      expect(build(keyParts.first).hashCode, build(keyParts.first).hashCode);
      for (final part in keyParts) {
        expect(
          build(part),
          isNot(build('other-$part')),
          reason: '$part is part of the identity',
        );
      }
    });
  }

  group('remaining archetype identities', () {
    pinsKey<Collection>(
      'Collection',
      keyParts: <String>['collectionId'],
      build: (collectionId) => Collection.fromTrusted(
        collectionId: collectionId,
        title: 'Trail',
        slug: 'trail',
        productKeys: const <String>[],
      ),
    );
    pinsKey<InventoryItem>(
      'InventoryItem',
      keyParts: <String>['warehouseId', 'sku'],
      build: (k) => InventoryItem.fromTrusted(
        warehouseId: 'wh-$k',
        sku: 'SKU-$k',
        onHand: 1,
        reserved: 0,
        backordered: false,
      ),
    );
    pinsKey<ProductReview>(
      'ProductReview',
      keyParts: <String>['productKey', 'reviewId'],
      build: (k) => ProductReview.fromTrusted(
        productKey: 'p-$k',
        reviewId: 'r-$k',
        rating: 5,
        body: 'ok',
        author: 'Ada',
        createdAt: at,
      ),
    );
    pinsKey<StorefrontPage>(
      'StorefrontPage',
      keyParts: <String>['slug'],
      build: (slug) => StorefrontPage.fromTrusted(
        slug: slug,
        title: 'Returns',
        body: '# 30 days',
        publishedAt: at,
      ),
    );
    pinsKey<Cart>(
      'Cart',
      keyParts: <String>['cartId'],
      build: (cartId) => Cart.fromTrusted(
        cartId: cartId,
        tenantId: 't1',
        marketCode: 'US',
        appliedPromo: null,
        locked: false,
      ),
    );
    pinsKey<PromotionRule>(
      'PromotionRule',
      keyParts: <String>['promoCode'],
      build: (promoCode) => PromotionRule.fromTrusted(
        promoCode: promoCode,
        percentOff: 10,
        minSubtotal: money,
      ),
    );
    pinsKey<CheckoutSession>(
      'CheckoutSession',
      keyParts: <String>['checkoutId'],
      build: (checkoutId) => CheckoutSession.fromTrusted(
        checkoutId: checkoutId,
        cartId: 'c1',
        step: 'payment',
        idempotencyKey: 'k1',
        paymentRef: null,
      ),
    );
    pinsKey<Order>(
      'Order',
      keyParts: <String>['orderId'],
      build: (orderId) => Order.fromTrusted(
        orderId: orderId,
        checkoutId: 'co1',
        total: money,
        status: 'placed',
        placedAt: at,
      ),
    );
    pinsKey<ReturnClaim>(
      'ReturnClaim',
      keyParts: <String>['orderId', 'claimId'],
      build: (k) => ReturnClaim.fromTrusted(
        orderId: 'o-$k',
        claimId: 'c-$k',
        reason: 'size',
        status: 'submitted',
      ),
    );
    pinsKey<SupportMessage>(
      'SupportMessage',
      keyParts: <String>['threadId', 'messageId'],
      build: (k) => SupportMessage.fromTrusted(
        threadId: 't-$k',
        messageId: 'm-$k',
        sender: 'buyer',
        body: 'hi',
        sentAt: at,
      ),
    );
  });
}
