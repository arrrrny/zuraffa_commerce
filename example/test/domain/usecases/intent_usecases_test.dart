import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart' hide Collection;
import 'package:zuraffa_commerce_example/src/data/datasources/store_cart_data_source.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_checkout_session_data_source.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_collection_data_source.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_customer_profile_data_source.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_promotion_rule_data_source.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_return_claim_data_source.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_store_product_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/add_to_cart.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/apply_promo.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/begin_checkout.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/browse_collection.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/complete_order.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/search_catalog.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/submit_return_claim.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/switch_market.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/switch_profile.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/toggle_wishlist.dart';

/// A store adapter that answers [readValue] for any key, so a use case over a
/// composite-key entity is exercised on both arms: a real store can never
/// address a composite row by the plain `String` id the generated repository
/// contract takes.
final class _ScriptedAdapter<T extends ZorphyEntityBase>
    implements ZfaStoreAdapter<T> {
  _ScriptedAdapter(this.descriptor, {this.readValue});

  @override
  final ZorphyEntityDescriptor<T> descriptor;

  T? readValue;
  bool readFails = false;

  @override
  Future<Result<T?, AppFailure>> read(Object key) async => readFails
      ? Err(AppFailure.storage(message: 'read broke'))
      : Ok(readValue);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late ZfaStore store;
  late ZfaContext context;

  setUp(() {
    store = ZfaStore(
      registry: ZfaTypeRegistry([
        Cart.descriptor,
        Collection.descriptor,
        CheckoutSession.descriptor,
        PromotionRule.descriptor,
        ReturnClaim.descriptor,
        CustomerProfile.descriptor,
        StoreProduct.descriptor,
      ]),
    );
    context = ZfaContext.root();
  });

  group('AddToCartUseCase', () {
    late InMemoryZfaStore<Cart> adapter;
    late AddToCartUseCase useCase;

    setUp(() {
      adapter = InMemoryZfaStore<Cart>(
        store: store,
        descriptor: Cart.descriptor,
      );
      useCase = AddToCartUseCase(StoreCartDataSource(adapter));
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
        AddToCartIntent(cartId: 'cart-7', variantKey: 'sku-1', quantity: 2),
        context,
      );

      expect(cart.cartId, 'cart-7');
      expect(cart.marketCode, 'USD');
    });

    test('an unknown cart id surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(
          AddToCartIntent(cartId: 'missing', variantKey: 'sku-1', quantity: 1),
          context,
        ),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'store.missing'),
        ),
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
          cartId: 'cart-9',
          tenantId: 'tenant-b',
          marketCode: 'EUR',
          locked: true,
        ),
      );

      final cart = await useCase.execute(
        BeginCheckoutIntent(cartId: 'cart-9'),
        context,
      );

      expect(cart.cartId, 'cart-9');
      expect(cart.locked, isTrue);
    });

    test('an unknown cart id surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(BeginCheckoutIntent(cartId: 'missing'), context),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'store.missing'),
        ),
      );
    });
  });

  group('SwitchMarketUseCase', () {
    late InMemoryZfaStore<Cart> adapter;
    late SwitchMarketUseCase useCase;

    setUp(() {
      adapter = InMemoryZfaStore<Cart>(
        store: store,
        descriptor: Cart.descriptor,
      );
      useCase = SwitchMarketUseCase(StoreCartDataSource(adapter));
    });

    test('reads the cart the intent names', () async {
      await adapter.upsert(
        Cart.fromTrusted(
          cartId: 'cart-us',
          tenantId: 'tenant-a',
          marketCode: 'USD',
          locked: false,
        ),
      );

      final cart = await useCase.execute(
        SwitchMarketIntent(marketCode: 'cart-us'),
        context,
      );

      expect(cart.marketCode, 'USD');
    });

    test('an unknown cart id surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(SwitchMarketIntent(marketCode: 'missing'), context),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'store.missing'),
        ),
      );
    });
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
          productKeys: ['acme/SKU-001'],
        ),
      );

      final collection = await useCase.execute(
        BrowseCollectionIntent(collectionId: 'shoes'),
        context,
      );

      expect(collection.title, 'Shoes');
      expect(collection.productKeys, ['acme/SKU-001']);
    });

    test('an unknown collection id surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(
          BrowseCollectionIntent(collectionId: 'missing'),
          context,
        ),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'store.missing'),
        ),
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
      useCase = CompleteOrderUseCase(StoreCheckoutSessionDataSource(adapter));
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

      expect(session.step, 'paymentAuthorized');
    });

    test('an unknown checkout id surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(
          CompleteOrderIntent(checkoutId: 'missing', idempotencyKey: 'key-1'),
          context,
        ),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'store.missing'),
        ),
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

      expect(rule.percentOff, 10);
    });

    test('an unknown promo code surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(
          ApplyPromoIntent(cartId: 'cart-7', promoCode: 'NOPE'),
          context,
        ),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'store.missing'),
        ),
      );
    });
  });

  group('SearchCatalogUseCase', () {
    late _ScriptedAdapter<StoreProduct> adapter;
    late SearchCatalogUseCase useCase;

    setUp(() {
      adapter = _ScriptedAdapter<StoreProduct>(StoreProduct.descriptor);
      useCase = SearchCatalogUseCase(StoreStoreProductDataSource(adapter));
    });

    test('reads the product the intent names', () async {
      adapter.readValue = StoreProduct.fromTrusted(
        sellerId: 'acme',
        sku: 'SKU-001',
        handle: 'shoe',
        title: 'Shoe',
        brand: 'Acme',
        category: 'shoes',
        isWishlisted: false,
      );

      final product = await useCase.execute(
        SearchCatalogIntent(term: 'shoe'),
        context,
      );

      expect(product.sku, 'SKU-001');
    });

    test('an unknown term surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(SearchCatalogIntent(term: 'missing'), context),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'store.missing'),
        ),
      );
    });

    test(
      'a store read failure propagates as the typed storage failure',
      () async {
        adapter.readFails = true;

        await expectLater(
          useCase.execute(SearchCatalogIntent(term: 'shoe'), context),
          throwsA(
            isA<AppFailure>()
                .having((f) => f.message, 'message', 'read broke')
                .having((f) => f.isRetryable, 'isRetryable', isTrue),
          ),
        );
      },
    );
  });

  group('ToggleWishlistUseCase', () {
    late _ScriptedAdapter<StoreProduct> adapter;
    late ToggleWishlistUseCase useCase;

    setUp(() {
      adapter = _ScriptedAdapter<StoreProduct>(StoreProduct.descriptor);
      useCase = ToggleWishlistUseCase(StoreStoreProductDataSource(adapter));
    });

    test('reads the product the intent names', () async {
      adapter.readValue = StoreProduct.fromTrusted(
        sellerId: 'acme',
        sku: 'SKU-002',
        handle: 'hat',
        title: 'Hat',
        brand: 'Acme',
        category: 'hats',
        isWishlisted: true,
      );

      final product = await useCase.execute(
        ToggleWishlistIntent(productKey: 'acme/SKU-002'),
        context,
      );

      expect(product.isWishlisted, isTrue);
    });

    test('an unknown product key surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(ToggleWishlistIntent(productKey: 'missing'), context),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'store.missing'),
        ),
      );
    });
  });

  group('SubmitReturnClaimUseCase', () {
    late _ScriptedAdapter<ReturnClaim> adapter;
    late SubmitReturnClaimUseCase useCase;

    setUp(() {
      adapter = _ScriptedAdapter<ReturnClaim>(ReturnClaim.descriptor);
      useCase = SubmitReturnClaimUseCase(StoreReturnClaimDataSource(adapter));
    });

    test('reads the claim the intent names', () async {
      adapter.readValue = ReturnClaim.fromTrusted(
        orderId: 'order-1',
        claimId: 'claim-1',
        reason: 'damaged',
        status: 'submitted',
      );

      final claim = await useCase.execute(
        SubmitReturnClaimIntent(orderId: 'order-1', reason: 'damaged'),
        context,
      );

      expect(claim.status, 'submitted');
    });

    test('an unknown order id surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(
          SubmitReturnClaimIntent(orderId: 'missing', reason: 'damaged'),
          context,
        ),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'store.missing'),
        ),
      );
    });
  });

  group('SwitchProfileUseCase', () {
    late _ScriptedAdapter<CustomerProfile> adapter;
    late SwitchProfileUseCase useCase;

    setUp(() {
      adapter = _ScriptedAdapter<CustomerProfile>(CustomerProfile.descriptor);
      useCase = SwitchProfileUseCase(StoreCustomerProfileDataSource(adapter));
    });

    test('reads the profile the intent names', () async {
      adapter.readValue = CustomerProfile.fromTrusted(
        tenantId: 'tenant-a',
        customerId: 'customer-1',
        displayName: 'Ada',
        email: 'ada@example.com',
      );

      final profile = await useCase.execute(
        SwitchProfileIntent(tenantId: 'tenant-a', customerId: 'customer-1'),
        context,
      );

      expect(profile.displayName, 'Ada');
    });

    test('an unknown tenant id surfaces the typed notFound', () async {
      await expectLater(
        useCase.execute(
          SwitchProfileIntent(tenantId: 'missing', customerId: 'customer-1'),
          context,
        ),
        throwsA(
          isA<AppFailure>().having((f) => f.code, 'code', 'store.missing'),
        ),
      );
    });
  });
}
