import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/application/catalog/catalog_query.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';

void main() {
  late CatalogQuery query;

  setUp(() {
    query = CatalogQuery(
      products: FakeCatalog.products(),
      collections: FakeCatalog.collections(),
    );
  });

  test('U11 browse returns only the collection\'s products', () {
    final shoes = query.browse('shoes');

    expect(shoes, isNotEmpty);
    expect(shoes.every((product) => product.category == 'shoes'), isTrue);
    expect(
      shoes.map((product) => '${product.sellerId}/${product.sku}').toSet(),
      FakeCatalog.collections().first.productKeys.toSet(),
    );
  });

  test('U12 browse with an unknown collection returns empty, not an error', () {
    expect(query.browse('no-such-collection'), isEmpty);
  });

  test('U13 search with an exact term returns one; no match returns empty', () {
    expect(query.search('Trail Runner').map((product) => product.sku), [
      'SKU-001',
    ]);
    expect(query.search('zzz-no-match'), isEmpty);
  });

  test('U14 bySlug returns the product, or null for an unknown slug', () {
    expect(query.bySlug('trail-runner')?.sku, 'SKU-001');
    expect(query.bySlug('no-such-slug'), isNull);
  });

  test('U15 bySlug is case-sensitive (boundary pinned both ways)', () {
    expect(query.bySlug('Trail-Runner'), isNull);
    expect(query.bySlug('trail-runner'), isNotNull);
  });
}
