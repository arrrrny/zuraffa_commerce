import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/data/datasources/store_store_product_data_source.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

StoreProduct _product(String sku) => StoreProduct.fromTrusted(
  sellerId: 'merchant-1',
  sku: sku,
  handle: sku,
  title: 'P $sku',
  brand: 'Acme',
  category: 'shoes',
  isWishlisted: false,
);

final class _ScriptedAdapter implements ZfaStoreAdapter<StoreProduct> {
  StoreProduct? readValue;
  bool readFails = false;
  bool writeFails = false;
  bool deleteFails = false;

  @override
  ZorphyEntityDescriptor<StoreProduct> get descriptor =>
      StoreProduct.descriptor;

  @override
  Future<Result<StoreProduct?, AppFailure>> read(Object key) async => readFails
      ? Err(AppFailure.storage(message: 'read broke'))
      : Ok(readValue);

  @override
  Future<Result<StoreProduct, AppFailure>> upsert(StoreProduct entity) async =>
      writeFails ? Err(AppFailure.storage(message: 'write broke')) : Ok(entity);

  @override
  Future<Result<StoreProduct, AppFailure>> patch(
    Object key,
    ZorphyPatch<StoreProduct> patch,
  ) async => writeFails
      ? Err(AppFailure.storage(message: 'patch broke'))
      : Ok(_product('patched'));

  @override
  Future<Result<StoreProduct?, AppFailure>> compareAndSet(
    Object key,
    bool Function(StoreProduct? current) predicate,
    StoreProduct Function(StoreProduct? current) next,
  ) async {
    if (writeFails) return Err(AppFailure.storage(message: 'cas broke'));
    if (!predicate(readValue)) return const Ok(null);
    return Ok(next(readValue));
  }

  @override
  Future<Result<bool, AppFailure>> delete(Object key) async => deleteFails
      ? Err(AppFailure.storage(message: 'delete broke'))
      : const Ok(true);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  late ZfaStore store;
  late _ScriptedAdapter adapter;
  late StoreStoreProductDataSource source;

  ZfaQuery<StoreProduct> query() => ZfaQuery(store, StoreProduct.descriptor);

  setUp(() {
    store = ZfaStore(registry: ZfaTypeRegistry([StoreProduct.descriptor]));
    adapter = _ScriptedAdapter();
    source = StoreStoreProductDataSource(adapter);
  });

  group('store-backed StoreProduct data source', () {
    test(
      'getById answers the row, a typed notFound, or the store error',
      () async {
        adapter.readValue = _product('s1');
        final found = await source.getById('s1', ZfaContext.root());
        adapter.readValue = null;
        final missing = await source.getById('nope', ZfaContext.root());
        adapter.readFails = true;
        final broken = await source.getById('s1', ZfaContext.root());

        expect(found.valueOrNull?.sku, 's1');
        expect(missing.errorOrNull, isA<AppFailure>());
        expect(broken.errorOrNull, isA<AppFailure>());
      },
    );

    test('query snapshots the store', () async {
      final ok = await source.query(query(), ZfaContext.root());

      expect(ok.valueOrNull, isEmpty);
    });

    test(
      'watch emits the snapshot, every change, and closes on dispose',
      () async {
        final seen = <int>[];
        final done = Completer<void>();
        final sub = source
            .watch(query(), ZfaContext.root())
            .listen(
              (result) => seen.add(result.valueOrNull?.length ?? -1),
              onDone: done.complete,
            );
        await Future<void>.delayed(Duration.zero);

        await source.save(_product('s1'), ZfaContext.root());
        await Future<void>.delayed(Duration.zero);
        await source.dispose();
        await done.future;
        await sub.cancel();

        expect(seen.first, 0);
        expect(seen.last, 0);
        expect(seen, hasLength(2));
      },
    );

    test('save answers the stored row or the store error', () async {
      final saved = await source.save(_product('s1'), ZfaContext.root());
      adapter.writeFails = true;
      final broken = await source.save(_product('s2'), ZfaContext.root());

      expect(saved.valueOrNull?.sku, 's1');
      expect(broken.errorOrNull, isA<AppFailure>());
    });

    test('patch answers the patched row or the store error', () async {
      final patched = await source.patch(
        's1',
        StoreProductPatch().withTitle('Renamed'),
        ZfaContext.root(),
      );
      adapter.writeFails = true;
      final broken = await source.patch(
        's1',
        StoreProductPatch().withTitle('Again'),
        ZfaContext.root(),
      );

      expect(patched.valueOrNull?.sku, 'patched');
      expect(broken.errorOrNull, isA<AppFailure>());
    });

    test(
      'compareAndSet swaps on accept, answers null on refuse, or the error',
      () async {
        adapter.readValue = _product('s1');
        final accepted = await source.compareAndSet(
          's1',
          (current) => current != null,
          (current) => _product('s2'),
          ZfaContext.root(),
        );
        final refused = await source.compareAndSet(
          's1',
          (current) => current == null,
          (current) => _product('s3'),
          ZfaContext.root(),
        );
        adapter.writeFails = true;
        final broken = await source.compareAndSet(
          's1',
          (current) => true,
          (current) => _product('s4'),
          ZfaContext.root(),
        );

        expect(accepted.valueOrNull?.sku, 's2');
        expect(refused.valueOrNull, isNull);
        expect(broken.errorOrNull, isA<AppFailure>());
      },
    );

    test('delete answers the store result', () async {
      final deleted = await source.delete('s1', ZfaContext.root());
      adapter.deleteFails = true;
      final broken = await source.delete('s1', ZfaContext.root());

      expect(deleted.errorOrNull, isNull);
      expect(broken.errorOrNull, isA<AppFailure>());
    });
  });
}
