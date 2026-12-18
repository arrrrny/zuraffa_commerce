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

  /// The composite variant: each key component is varied ALONE while every
  /// other stays fixed, so a part cannot pass on another part's variation.
  void pinsCompositeKey<T>(
    String name, {
    required T Function(Map<String, String> parts) build,
    required List<String> keyParts,
  }) {
    Map<String, String> base() => <String, String>{
      for (final part in keyParts) part: 'base',
    };
    test('$name identity keys on (${keyParts.join(', ')})', () {
      expect(build(base()), build(base()));
      expect(build(base()).hashCode, build(base()).hashCode);
      for (final part in keyParts) {
        final varied = base()..[part] = 'other';
        expect(
          build(varied),
          isNot(build(base())),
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
    pinsCompositeKey<InventoryItem>(
      'InventoryItem',
      keyParts: <String>['warehouseId', 'sku'],
      build: (parts) => InventoryItem.fromTrusted(
        warehouseId: parts['warehouseId']!,
        sku: parts['sku']!,
        onHand: 1,
        reserved: 0,
        backordered: false,
      ),
    );
    pinsCompositeKey<ProductReview>(
      'ProductReview',
      keyParts: <String>['productKey', 'reviewId'],
      build: (parts) => ProductReview.fromTrusted(
        productKey: parts['productKey']!,
        reviewId: parts['reviewId']!,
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
    pinsCompositeKey<ReturnClaim>(
      'ReturnClaim',
      keyParts: <String>['orderId', 'claimId'],
      build: (parts) => ReturnClaim.fromTrusted(
        orderId: parts['orderId']!,
        claimId: parts['claimId']!,
        reason: 'size',
        status: 'submitted',
      ),
    );
    pinsCompositeKey<SupportMessage>(
      'SupportMessage',
      keyParts: <String>['threadId', 'messageId'],
      build: (parts) => SupportMessage.fromTrusted(
        threadId: parts['threadId']!,
        messageId: parts['messageId']!,
        sender: 'buyer',
        body: 'hi',
        sentAt: at,
        reactions: const <String>[],
      ),
    );
  });
}
