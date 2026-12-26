import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_collection_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/entities/collection/collection.dart';
import 'package:zuraffa_commerce_example/src/domain/intents/browse_collection_intent/browse_collection_intent.dart';
import 'package:zuraffa_commerce_example/src/domain/usecases/browse_collection.dart';
import 'package:zuraffa_core/testing.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

void main() {
  late ZfaStore store;
  late ZfaContext context;

  setUp(() {
    store = ZfaStore(registry: ZfaTypeRegistry([Collection.descriptor]));
    context = ZfaContext.root();
  });

  group('BrowseCollectionUseCase', () {
    test('happy path: valid intent returns Ok(expected collection)', () async {
      final adapter = InMemoryZfaStore<Collection>(
        store: store,
        descriptor: Collection.descriptor,
      );
      await adapter.upsert(
        Collection.fromTrusted(
          collectionId: 'shoes',
          title: 'Shoes',
          slug: 'shoes',
          productKeys: ['acme-outdoors/SKU-001'],
        ),
      );
      final useCase = BrowseCollectionUseCase(
        StoreCollectionDataSource(adapter),
      );

      final result = await useCase.call(
        BrowseCollectionIntent(collectionId: 'shoes'),
        context,
      );

      expect(result.isOk, isTrue);
      expect(result.valueOrNull?.collectionId, 'shoes');
      expect(result.valueOrNull?.productKeys, ['acme-outdoors/SKU-001']);
    });

    test('storage failure: FaultInjectingStoreAdapter returns Err(AppFailure), '
        'no raw exception escapes', () async {
      final delegate = InMemoryZfaStore<Collection>(
        store: store,
        descriptor: Collection.descriptor,
      );
      final faults = FaultInjectingStoreAdapter<Collection>(delegate)
        ..inject(
          ZfaStoreOp.read,
          AppFailure.storage(message: 'read broke', code: 'store.io'),
        );
      final useCase = BrowseCollectionUseCase(
        StoreCollectionDataSource(faults),
      );

      final result = await useCase.call(
        BrowseCollectionIntent(collectionId: 'shoes'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull, isA<AppFailure>());
      expect(result.errorOrNull?.code, 'store.io');
    });

    test(
      'cancellation: pre-cancelled ZfaContext returns Err(CancelledFailure)',
      () async {
        final adapter = InMemoryZfaStore<Collection>(
          store: store,
          descriptor: Collection.descriptor,
        );
        await adapter.upsert(
          Collection.fromTrusted(
            collectionId: 'shoes',
            title: 'Shoes',
            slug: 'shoes',
            productKeys: ['acme-outdoors/SKU-001'],
          ),
        );
        final useCase = BrowseCollectionUseCase(
          StoreCollectionDataSource(adapter),
        );
        final cancelled = ZfaContext.root(
          cancellation: CancellationToken()..cancel(),
        );

        final result = await useCase.call(
          BrowseCollectionIntent(collectionId: 'shoes'),
          cancelled,
        );

        expect(result.isErr, isTrue);
        expect(result.errorOrNull, isA<CancelledFailure>());
      },
    );

    test('boundary: missing collection key returns Err(notFound)', () async {
      final adapter = InMemoryZfaStore<Collection>(
        store: store,
        descriptor: Collection.descriptor,
      );
      final useCase = BrowseCollectionUseCase(
        StoreCollectionDataSource(adapter),
      );

      final result = await useCase.call(
        BrowseCollectionIntent(collectionId: 'missing'),
        context,
      );

      expect(result.isErr, isTrue);
      expect(result.errorOrNull?.code, 'store.missing');
    });
  });
}
