import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/cart/cart.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/cart_line/cart_line.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/checkout_session/checkout_session.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/collection/collection.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/customer_profile/customer_profile.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/inventory_item/inventory_item.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/order/order.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/product_review/product_review.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/product_variant/product_variant.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/promotion_rule/promotion_rule.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/return_claim/return_claim.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/store_product/store_product.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/storefront_page/storefront_page.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/support_message/support_message.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

void main() {
  // Sampled at the boundaries (no property-based library in this stack): one
  // fully-populated sample per archetype, including nullable and money fields.
  final at = DateTime.utc(2026, 12, 17, 12);
  const money = ZfaMoney(amountMinor: 12999, currencyCode: 'USD');

  final collection = Collection.fromTrusted(
    collectionId: 'col-1',
    title: 'Trail',
    slug: 'trail',
    productKeys: const <String>['seller-a/SKU-1'],
  );
  final product = StoreProduct.fromTrusted(
    sellerId: 'seller-a',
    sku: 'SKU-1',
    handle: 'trail-shoe',
    title: 'Trail Shoe',
    brand: 'Acme',
    category: 'shoes',
    isWishlisted: true,
  );
  final variant = ProductVariant.fromTrusted(
    sellerId: 'seller-a',
    sku: 'SKU-1',
    variantId: 'V1',
    name: 'Trail Shoe 42',
    price: money,
    stock: 3,
  );
  final inventory = InventoryItem.fromTrusted(
    warehouseId: 'wh-1',
    sku: 'SKU-1',
    onHand: 10,
    reserved: 2,
    backordered: false,
  );
  final review = ProductReview.fromTrusted(
    productKey: 'seller-a/SKU-1',
    reviewId: 'rev-1',
    rating: 5,
    body: 'Great grip',
    author: 'Ada',
    createdAt: at,
  );
  final page = StorefrontPage.fromTrusted(
    slug: 'returns',
    title: 'Returns',
    body: '# 30 days',
    publishedAt: at,
  );
  final cart = Cart.fromTrusted(
    cartId: 'cart-1',
    tenantId: 'tenant-1',
    marketCode: 'US',
    appliedPromo: 'TRAIL10',
    locked: false,
  );
  final line = CartLine.fromTrusted(
    cartId: 'cart-1',
    variantKey: 'seller-a/SKU-1/V1',
    quantity: 2,
    unitPrice: money,
  );
  final promo = PromotionRule.fromTrusted(
    promoCode: 'TRAIL10',
    percentOff: 10,
    minSubtotal: money,
  );
  final checkout = CheckoutSession.fromTrusted(
    checkoutId: 'co-1',
    cartId: 'cart-1',
    step: 'payment',
    idempotencyKey: 'idem-1',
    paymentRef: 'pi_123',
  );
  final order = Order.fromTrusted(
    orderId: 'ord-1',
    checkoutId: 'co-1',
    total: money,
    status: 'placed',
    placedAt: at,
  );
  final claim = ReturnClaim.fromTrusted(
    orderId: 'ord-1',
    claimId: 'claim-1',
    reason: 'size',
    status: 'submitted',
  );
  final profile = CustomerProfile.fromTrusted(
    tenantId: 'tenant-1',
    customerId: 'cust-1',
    displayName: 'Ada',
    email: 'ada@example.com',
  );
  final message = SupportMessage.fromTrusted(
    threadId: 'thr-1',
    messageId: 'msg-1',
    sender: 'buyer',
    body: 'Where is my order?',
    sentAt: at,
    reactions: const <String>[],
  );

  group('every archetype round-trips its wire codec unchanged', () {
    test('Collection', () {
      expect(Collection.fromWire(collection.toWire()).valueOrNull, collection);
    });
    test('StoreProduct', () {
      expect(StoreProduct.fromWire(product.toWire()).valueOrNull, product);
    });
    test('ProductVariant', () {
      expect(ProductVariant.fromWire(variant.toWire()).valueOrNull, variant);
    });
    test('InventoryItem', () {
      expect(InventoryItem.fromWire(inventory.toWire()).valueOrNull, inventory);
    });
    test('ProductReview', () {
      expect(ProductReview.fromWire(review.toWire()).valueOrNull, review);
    });
    test('StorefrontPage', () {
      expect(StorefrontPage.fromWire(page.toWire()).valueOrNull, page);
    });
    test('Cart', () {
      expect(Cart.fromWire(cart.toWire()).valueOrNull, cart);
    });
    test('CartLine', () {
      expect(CartLine.fromWire(line.toWire()).valueOrNull, line);
    });
    test('PromotionRule', () {
      expect(PromotionRule.fromWire(promo.toWire()).valueOrNull, promo);
    });
    test('CheckoutSession', () {
      expect(CheckoutSession.fromWire(checkout.toWire()).valueOrNull, checkout);
    });
    test('Order', () {
      expect(Order.fromWire(order.toWire()).valueOrNull, order);
    });
    test('ReturnClaim', () {
      expect(ReturnClaim.fromWire(claim.toWire()).valueOrNull, claim);
    });
    test('CustomerProfile', () {
      expect(CustomerProfile.fromWire(profile.toWire()).valueOrNull, profile);
    });
    test('SupportMessage', () {
      expect(SupportMessage.fromWire(message.toWire()).valueOrNull, message);
    });
  });

  group('malformed wire payloads yield BoundaryErr, never a throw', () {
    test('StoreProduct', () {
      final result = StoreProduct.fromWire(<String, Object?>{'sellerId': 42});

      expect(result, isA<BoundaryErr<StoreProduct>>());
    });
    test('Order with a non-map money field', () {
      final result = Order.fromWire(<String, Object?>{'total': 'not-a-map'});

      expect(result, isA<BoundaryErr<Order>>());
    });
  });
}
