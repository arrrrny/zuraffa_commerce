import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_store_product_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/store_product/store_product.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/toggle_wishlist_intent/toggle_wishlist_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/toggle_wishlist.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

/// A store adapter that answers [readValue] for any key, so a use case over a
/// composite-key entity is exercised on both arms: a real store can never
/// address a composite row by the plain `String` id the generated repository
/// contract expects.
final class _ScriptedAdapter<T extends ZorphyEntityBase<Object?>>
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
  late ZfaContext context;

  setUp(() {
    context = ZfaContext.root();
  });

  group('ToggleWishlistUseCase', () {
    test('happy path: valid intent returns Ok(expected product)', () async {
      final adapter = _ScriptedAdapter<StoreProduct>(StoreProduct.descriptor)
        ..readValue = StoreProduct.fromTrusted(
          sellerId: 'acme',
          sku: 'SKU-002',
          handle: 'hat',
          title: 'Hat',
          brand: 'Acme',
          category: 'hats',
          isWishlisted: true,
        );
      final useCase = ToggleWishlistUseCase(
        StoreStoreProductDataSource(adapter),
      );

      final result = await useCase.call(
        ToggleWishlistIntent(productKey: 'acme/SKU-002'),
        context,
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.isWishlisted, isTrue);
    });

    test('storage failure: FaultInjectingStoreAdapter returns Err(AppFailure), '
        'no raw exception escapes', () async {
      final delegate = _ScriptedAdapter<StoreProduct>(StoreProduct.descriptor);
      final faults = FaultInjectingStoreAdapter<StoreProduct>(delegate)
        ..inject(
          ZfaStoreOp.read,
          AppFailure.storage(message: 'read broke', code: 'store.io'),
        );
      final useCase = ToggleWishlistUseCase(
        StoreStoreProductDataSource(faults),
      );

      final result = await useCase.call(
        ToggleWishlistIntent(productKey: 'acme/SKU-002'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppFailure>());
      expect(result.errorOrNull?.code, 'store.io');
    });

    test(
      'cancellation: pre-cancelled ZfaContext returns Err(CancelledFailure)',
      () async {
        final adapter = _ScriptedAdapter<StoreProduct>(StoreProduct.descriptor)
          ..readValue = StoreProduct.fromTrusted(
            sellerId: 'acme',
            sku: 'SKU-002',
            handle: 'hat',
            title: 'Hat',
            brand: 'Acme',
            category: 'hats',
            isWishlisted: true,
          );
        final useCase = ToggleWishlistUseCase(
          StoreStoreProductDataSource(adapter),
        );
        final cancelled = ZfaContext.root(
          cancellation: CancellationToken()..cancel(),
        );

        final result = await useCase.call(
          ToggleWishlistIntent(productKey: 'acme/SKU-002'),
          cancelled,
        );

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, isA<CancelledFailure>());
      },
    );

    test('boundary: missing product key returns Err(notFound)', () async {
      final adapter = _ScriptedAdapter<StoreProduct>(StoreProduct.descriptor);
      final useCase = ToggleWishlistUseCase(
        StoreStoreProductDataSource(adapter),
      );

      final result = await useCase.call(
        ToggleWishlistIntent(productKey: 'missing'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'store.missing');
    });
  });
}
