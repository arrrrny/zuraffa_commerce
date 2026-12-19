import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/files/catalog_csv_importer.dart';

void main() {
  InMemoryZfaStore<StoreProduct> productsOn() => InMemoryZfaStore<StoreProduct>(
    store: ZfaStore(registry: ZfaTypeRegistry([StoreProduct.descriptor])),
    descriptor: StoreProduct.descriptor,
  );

  const header = 'sku,title,brand,category,handle';

  group('catalog CSV import', () {
    test('U47 valid rows are imported', () async {
      final store = productsOn();
      final importer = CatalogCsvImporter(products: store);

      final report = await importer.import(
        '$header\ns1,Shoe A,Acme,shoes,shoe-a\ns2,Shoe B,Acme,shoes,shoe-b',
      );

      expect(report.valueOrNull?.imported, 2);
      expect((await store.readAll()).valueOrNull, hasLength(2));
    });

    test('U48 a malformed row is reported with its row number and the rest '
        'still import', () async {
      final store = productsOn();
      final importer = CatalogCsvImporter(products: store);

      final report = await importer.import(
        '$header\ns1,Shoe A,Acme,shoes,shoe-a\nbroken-row\ns2,Shoe B,Acme,shoes,shoe-b',
      );

      expect(report.valueOrNull?.imported, 2);
      expect(report.valueOrNull?.errors.single.row, 3);
      expect((await store.readAll()).valueOrNull, hasLength(2));
    });

    test('U49 a duplicated SKU resolves last-row-wins and reports the '
        'conflict', () async {
      final store = productsOn();
      final importer = CatalogCsvImporter(products: store);

      final report = await importer.import(
        '$header\ns1,First,Acme,shoes,shoe-a\ns1,Second,Acme,shoes,shoe-a',
      );

      final stored = (await store.readAll()).valueOrNull!.single;
      expect(stored.title, 'Second');
      expect(report.valueOrNull?.conflicts, ['s1']);
    });

    test('U50 an empty CSV imports nothing and reports no errors', () async {
      final importer = CatalogCsvImporter(products: productsOn());

      final report = await importer.import('');

      expect(report.valueOrNull?.imported, 0);
      expect(report.valueOrNull?.errors, isEmpty);
    });

    test('U44 a row without sku or title is reported', () async {
      final importer = CatalogCsvImporter(products: productsOn());

      final report = await importer.import(
        '$header\n,Shoe A,Acme,shoes,shoe-a',
      );

      expect(report.valueOrNull?.errors.single.reason, contains('required'));
    });

    test('U44 a failing product write is a typed failure', () async {
      final importer = CatalogCsvImporter(
        products: _BrokenProducts(productsOn()),
      );

      final report = await importer.import(
        '$header\ns1,Shoe A,Acme,shoes,shoe-a',
      );

      expect(report.errorOrNull, isA<AppFailure>());
    });
  });
}

final class _BrokenProducts implements ZfaStoreAdapter<StoreProduct> {
  _BrokenProducts(this._reads);

  final ZfaStoreAdapter<StoreProduct> _reads;

  @override
  ZorphyEntityDescriptor<StoreProduct> get descriptor => _reads.descriptor;

  @override
  Future<Result<StoreProduct, AppFailure>> upsert(StoreProduct entity) async =>
      Err(AppFailure.storage(message: 'write broke'));

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
