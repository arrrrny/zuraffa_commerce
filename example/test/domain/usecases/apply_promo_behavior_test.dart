import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_promotion_rule_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/promotion_rule/promotion_rule.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/apply_promo_intent/apply_promo_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/apply_promo.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

void main() {
  late ZfaStore store;
  late ZfaContext context;

  setUp(() {
    store = ZfaStore(registry: ZfaTypeRegistry([PromotionRule.descriptor]));
    context = ZfaContext.root();
  });

  group('ApplyPromoUseCase', () {
    test('happy path: valid intent returns Ok(expected rule)', () async {
      final adapter = InMemoryZfaStore<PromotionRule>(
        store: store,
        descriptor: PromotionRule.descriptor,
      );
      await adapter.upsert(
        PromotionRule.fromTrusted(
          promoCode: 'SPRING10',
          percentOff: 10,
          minSubtotal: ZfaMoney(amountMinor: 5000, currencyCode: 'USD'),
        ),
      );
      final useCase = ApplyPromoUseCase(StorePromotionRuleDataSource(adapter));

      final result = await useCase.call(
        ApplyPromoIntent(cartId: 'cart-7', promoCode: 'SPRING10'),
        context,
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.promoCode, 'SPRING10');
      expect(result.valueOrNull?.percentOff, 10);
    });

    test('storage failure: FaultInjectingStoreAdapter returns Err(AppFailure), '
        'no raw exception escapes', () async {
      final delegate = InMemoryZfaStore<PromotionRule>(
        store: store,
        descriptor: PromotionRule.descriptor,
      );
      final faults = FaultInjectingStoreAdapter<PromotionRule>(delegate)
        ..inject(
          ZfaStoreOp.read,
          AppFailure.storage(message: 'read broke', code: 'store.io'),
        );
      final useCase = ApplyPromoUseCase(StorePromotionRuleDataSource(faults));

      final result = await useCase.call(
        ApplyPromoIntent(cartId: 'cart-7', promoCode: 'SPRING10'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppFailure>());
      expect(result.errorOrNull?.code, 'store.io');
    });

    test(
      'cancellation: pre-cancelled ZfaContext returns Err(CancelledFailure)',
      () async {
        final adapter = InMemoryZfaStore<PromotionRule>(
          store: store,
          descriptor: PromotionRule.descriptor,
        );
        await adapter.upsert(
          PromotionRule.fromTrusted(
            promoCode: 'SPRING10',
            percentOff: 10,
            minSubtotal: ZfaMoney(amountMinor: 5000, currencyCode: 'USD'),
          ),
        );
        final useCase = ApplyPromoUseCase(
          StorePromotionRuleDataSource(adapter),
        );
        final cancelled = ZfaContext.root(
          cancellation: CancellationToken()..cancel(),
        );

        final result = await useCase.call(
          ApplyPromoIntent(cartId: 'cart-7', promoCode: 'SPRING10'),
          cancelled,
        );

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, isA<CancelledFailure>());
      },
    );

    test('boundary: missing promo code returns Err(notFound)', () async {
      final adapter = InMemoryZfaStore<PromotionRule>(
        store: store,
        descriptor: PromotionRule.descriptor,
      );
      final useCase = ApplyPromoUseCase(StorePromotionRuleDataSource(adapter));

      final result = await useCase.call(
        ApplyPromoIntent(cartId: 'cart-7', promoCode: 'NOPE'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'store.missing');
    });
  });
}
