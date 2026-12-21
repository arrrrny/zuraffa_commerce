import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart' hide Collection;
import 'package:zuraffa_commerce_example/src/data/datasources/store_cart_data_source.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_checkout_session_data_source.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_collection_data_source.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_promotion_rule_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/apply_promo.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/begin_checkout.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/browse_collection.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/complete_order.dart';

/// Every generated use case carries its intent's identity into the generated
/// repository contract, and a missing row surfaces as the typed failure.
void main() {
  late ZfaStore store;
  late ZfaContext context;

  setUp(() {
    store = ZfaStore(
      registry: ZfaTypeRegistry([
        Collection.descriptor,
        Cart.descriptor,
        CheckoutSession.descriptor,
        PromotionRule.descriptor,
      ]),
    );
    context = ZfaContext.root();
  });

  group('BrowseCollectionUseCase', () {
    late InMemoryZfaStore<Collection> adapter;
    late BrowseCollectionUseCase useCase;

    setUp(() {
      adapter = InMemoryZfaStore<Collection>(
        store: store,
        descriptor: Collection.descriptor,
      );
      useCase = BrowseCollectionUseCase(StoreCollectionDataSource(adapter));
    });

    test('reads the collection the intent names', () async {
      await adapter.upsert(
        Collection.fromTrusted(
          collectionId: 'shoes',
          title: 'Shoes',
          slug: 'shoes',
          productKeys: ['acme-outdoors/SKU-001'],
        ),
      );

      final collection = await useCase.execute(
        BrowseCollectionIntent(collectionId: 'shoes'),
        context,
      );

      expect(collection.collectionId, 'shoes');
      expect(collection.productKeys, ['acme-outdoors/SKU-001']);
    });

    test('an unknown collection id surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(
          BrowseCollectionIntent(collectionId: 'missing'),
          context,
        ),
        throwsA(isA<AppFailure>()),
      );
    });
  });

  group('BeginCheckoutUseCase', () {
    late InMemoryZfaStore<Cart> adapter;
    late BeginCheckoutUseCase useCase;

    setUp(() {
      adapter = InMemoryZfaStore<Cart>(
        store: store,
        descriptor: Cart.descriptor,
      );
      useCase = BeginCheckoutUseCase(StoreCartDataSource(adapter));
    });

    test('reads the cart the intent names', () async {
      await adapter.upsert(
        Cart.fromTrusted(
          cartId: 'cart-7',
          tenantId: 'tenant-a',
          marketCode: 'USD',
          locked: false,
        ),
      );

      final cart = await useCase.execute(
        BeginCheckoutIntent(cartId: 'cart-7'),
        context,
      );

      expect(cart.cartId, 'cart-7');
      expect(cart.tenantId, 'tenant-a');
    });

    test('an unknown cart id surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(BeginCheckoutIntent(cartId: 'missing'), context),
        throwsA(isA<AppFailure>()),
      );
    });
  });

  group('CompleteOrderUseCase', () {
    late InMemoryZfaStore<CheckoutSession> adapter;
    late CompleteOrderUseCase useCase;

    setUp(() {
      adapter = InMemoryZfaStore<CheckoutSession>(
        store: store,
        descriptor: CheckoutSession.descriptor,
      );
      useCase = CompleteOrderUseCase(
        StoreCheckoutSessionDataSource(adapter),
      );
    });

    test('reads the checkout session the intent names', () async {
      await adapter.upsert(
        CheckoutSession.fromTrusted(
          checkoutId: 'checkout-3',
          cartId: 'cart-7',
          step: 'paymentAuthorized',
          idempotencyKey: 'key-1',
        ),
      );

      final session = await useCase.execute(
        CompleteOrderIntent(checkoutId: 'checkout-3', idempotencyKey: 'key-1'),
        context,
      );

      expect(session.checkoutId, 'checkout-3');
      expect(session.step, 'paymentAuthorized');
    });

    test('an unknown checkout id surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(
          CompleteOrderIntent(checkoutId: 'missing', idempotencyKey: 'key-1'),
          context,
        ),
        throwsA(isA<AppFailure>()),
      );
    });
  });

  group('ApplyPromoUseCase', () {
    late InMemoryZfaStore<PromotionRule> adapter;
    late ApplyPromoUseCase useCase;

    setUp(() {
      adapter = InMemoryZfaStore<PromotionRule>(
        store: store,
        descriptor: PromotionRule.descriptor,
      );
      useCase = ApplyPromoUseCase(StorePromotionRuleDataSource(adapter));
    });

    test('reads the promotion rule the intent names', () async {
      await adapter.upsert(
        PromotionRule.fromTrusted(
          promoCode: 'SPRING10',
          percentOff: 10,
          minSubtotal: ZfaMoney(amountMinor: 5000, currencyCode: 'USD'),
        ),
      );

      final rule = await useCase.execute(
        ApplyPromoIntent(cartId: 'cart-7', promoCode: 'SPRING10'),
        context,
      );

      expect(rule.promoCode, 'SPRING10');
      expect(rule.percentOff, 10);
    });

    test('an unknown promo code surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(
          ApplyPromoIntent(cartId: 'cart-7', promoCode: 'NOPE'),
          context,
        ),
        throwsA(isA<AppFailure>()),
      );
    });
  });
}
