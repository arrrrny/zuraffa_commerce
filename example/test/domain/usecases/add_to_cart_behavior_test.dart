import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_cart_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/cart/cart.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/add_to_cart_intent/add_to_cart_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/add_to_cart.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

void main() {
  late ZfaStore store;
  late ZfaContext context;

  setUp(() {
    store = ZfaStore(registry: ZfaTypeRegistry([Cart.descriptor]));
    context = ZfaContext.root();
  });

  group('AddToCartUseCase', () {
    test('happy path: valid intent returns Ok(expected cart)', () async {
      final adapter = InMemoryZfaStore<Cart>(
        store: store,
        descriptor: Cart.descriptor,
      );
      await adapter.upsert(
        Cart.fromTrusted(
          cartId: 'cart-7',
          tenantId: 'tenant-a',
          marketCode: 'USD',
          locked: false,
        ),
      );
      final useCase = AddToCartUseCase(StoreCartDataSource(adapter));

      final result = await useCase.call(
        AddToCartIntent(cartId: 'cart-7', variantKey: 'sku-1', quantity: 2),
        context,
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.cartId, 'cart-7');
      expect(result.valueOrNull?.marketCode, 'USD');
    });

    test('storage failure: FaultInjectingStoreAdapter returns Err(AppFailure), '
        'no raw exception escapes', () async {
      final delegate = InMemoryZfaStore<Cart>(
        store: store,
        descriptor: Cart.descriptor,
      );
      final faults = FaultInjectingStoreAdapter<Cart>(delegate)
        ..inject(
          ZfaStoreOp.read,
          AppFailure.storage(message: 'read broke', code: 'store.io'),
        );
      final useCase = AddToCartUseCase(StoreCartDataSource(faults));

      final result = await useCase.call(
        AddToCartIntent(cartId: 'cart-7', variantKey: 'sku-1', quantity: 1),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppFailure>());
      expect(result.errorOrNull?.code, 'store.io');
    });

    test(
      'cancellation: pre-cancelled ZfaContext returns Err(CancelledFailure)',
      () async {
        final adapter = InMemoryZfaStore<Cart>(
          store: store,
          descriptor: Cart.descriptor,
        );
        await adapter.upsert(
          Cart.fromTrusted(
            cartId: 'cart-7',
            tenantId: 'tenant-a',
            marketCode: 'USD',
            locked: false,
          ),
        );
        final useCase = AddToCartUseCase(StoreCartDataSource(adapter));
        final cancelled = ZfaContext.root(
          cancellation: CancellationToken()..cancel(),
        );

        final result = await useCase.call(
          AddToCartIntent(cartId: 'cart-7', variantKey: 'sku-1', quantity: 1),
          cancelled,
        );

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, isA<CancelledFailure>());
      },
    );

    test('boundary: missing cart key returns Err(notFound)', () async {
      final adapter = InMemoryZfaStore<Cart>(
        store: store,
        descriptor: Cart.descriptor,
      );
      final useCase = AddToCartUseCase(StoreCartDataSource(adapter));

      final result = await useCase.call(
        AddToCartIntent(cartId: 'missing', variantKey: 'sku-1', quantity: 1),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'store.missing');
    });
  });
}
