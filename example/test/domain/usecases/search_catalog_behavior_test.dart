import 'package:flutter_test/flutter_test.dart';
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_store_product_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/store_product/store_product.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/search_catalog_intent/search_catalog_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/search_catalog.dart';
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

  group('SearchCatalogUseCase', () {
    test('happy path: valid intent returns Ok(expected product)', () async {
      final adapter = _ScriptedAdapter<StoreProduct>(StoreProduct.descriptor)
        ..readValue = StoreProduct.fromTrusted(
          sellerId: 'acme',
          sku: 'SKU-001',
          handle: 'shoe',
          title: 'Shoe',
          brand: 'Acme',
          category: 'shoes',
          isWishlisted: false,
        );
      final useCase = SearchCatalogUseCase(
        StoreStoreProductDataSource(adapter),
      );

      final result = await useCase.call(
        SearchCatalogIntent(term: 'shoe'),
        context,
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.sku, 'SKU-001');
    });

    test('storage failure: FaultInjectingStoreAdapter returns Err(AppFailure), '
        'no raw exception escapes', () async {
      final delegate = _ScriptedAdapter<StoreProduct>(StoreProduct.descriptor);
      final faults = FaultInjectingStoreAdapter<StoreProduct>(delegate)
        ..inject(
          ZfaStoreOp.read,
          AppFailure.storage(message: 'read broke', code: 'store.io'),
        );
      final useCase = SearchCatalogUseCase(StoreStoreProductDataSource(faults));

      final result = await useCase.call(
        SearchCatalogIntent(term: 'shoe'),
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
            sku: 'SKU-001',
            handle: 'shoe',
            title: 'Shoe',
            brand: 'Acme',
            category: 'shoes',
            isWishlisted: false,
          );
        final useCase = SearchCatalogUseCase(
          StoreStoreProductDataSource(adapter),
        );
        final cancelled = ZfaContext.root(
          cancellation: CancellationToken()..cancel(),
        );

        final result = await useCase.call(
          SearchCatalogIntent(term: 'shoe'),
          cancelled,
        );

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, isA<CancelledFailure>());
      },
    );

    test('boundary: missing product key returns Err(notFound)', () async {
      final adapter = _ScriptedAdapter<StoreProduct>(StoreProduct.descriptor);
      final useCase = SearchCatalogUseCase(
        StoreStoreProductDataSource(adapter),
      );

      final result = await useCase.call(
        SearchCatalogIntent(term: 'missing'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'store.missing');
    });
  });
}
