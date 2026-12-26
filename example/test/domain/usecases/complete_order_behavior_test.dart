import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_checkout_session_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/checkout_session/checkout_session.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/complete_order_intent/complete_order_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/complete_order.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

void main() {
  late ZfaStore store;
  late ZfaContext context;

  setUp(() {
    store = ZfaStore(registry: ZfaTypeRegistry([CheckoutSession.descriptor]));
    context = ZfaContext.root();
  });

  group('CompleteOrderUseCase', () {
    test('happy path: valid intent returns Ok(expected session)', () async {
      final adapter = InMemoryZfaStore<CheckoutSession>(
        store: store,
        descriptor: CheckoutSession.descriptor,
      );
      await adapter.upsert(
        CheckoutSession.fromTrusted(
          checkoutId: 'checkout-3',
          cartId: 'cart-7',
          step: 'paymentAuthorized',
          idempotencyKey: 'key-1',
        ),
      );
      final useCase = CompleteOrderUseCase(
        StoreCheckoutSessionDataSource(adapter),
      );

      final result = await useCase.call(
        CompleteOrderIntent(checkoutId: 'checkout-3', idempotencyKey: 'key-1'),
        context,
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.checkoutId, 'checkout-3');
      expect(result.valueOrNull?.step, 'paymentAuthorized');
    });

    test('storage failure: FaultInjectingStoreAdapter returns Err(AppFailure), '
        'no raw exception escapes', () async {
      final delegate = InMemoryZfaStore<CheckoutSession>(
        store: store,
        descriptor: CheckoutSession.descriptor,
      );
      final faults = FaultInjectingStoreAdapter<CheckoutSession>(delegate)
        ..inject(
          ZfaStoreOp.read,
          AppFailure.storage(message: 'read broke', code: 'store.io'),
        );
      final useCase = CompleteOrderUseCase(
        StoreCheckoutSessionDataSource(faults),
      );

      final result = await useCase.call(
        CompleteOrderIntent(checkoutId: 'checkout-3', idempotencyKey: 'key-1'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppFailure>());
      expect(result.errorOrNull?.code, 'store.io');
    });

    test(
      'cancellation: pre-cancelled ZfaContext returns Err(CancelledFailure)',
      () async {
        final adapter = InMemoryZfaStore<CheckoutSession>(
          store: store,
          descriptor: CheckoutSession.descriptor,
        );
        await adapter.upsert(
          CheckoutSession.fromTrusted(
            checkoutId: 'checkout-3',
            cartId: 'cart-7',
            step: 'paymentAuthorized',
            idempotencyKey: 'key-1',
          ),
        );
        final useCase = CompleteOrderUseCase(
          StoreCheckoutSessionDataSource(adapter),
        );
        final cancelled = ZfaContext.root(
          cancellation: CancellationToken()..cancel(),
        );

        final result = await useCase.call(
          CompleteOrderIntent(
            checkoutId: 'checkout-3',
            idempotencyKey: 'key-1',
          ),
          cancelled,
        );

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, isA<CancelledFailure>());
      },
    );

    test('boundary: missing checkout key returns Err(notFound)', () async {
      final adapter = InMemoryZfaStore<CheckoutSession>(
        store: store,
        descriptor: CheckoutSession.descriptor,
      );
      final useCase = CompleteOrderUseCase(
        StoreCheckoutSessionDataSource(adapter),
      );

      final result = await useCase.call(
        CompleteOrderIntent(checkoutId: 'missing', idempotencyKey: 'key-1'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'store.missing');
    });
  });
}
