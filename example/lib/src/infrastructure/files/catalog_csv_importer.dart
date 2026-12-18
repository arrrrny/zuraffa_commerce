import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// Imports a merchant CSV catalog into the product store.
///
/// Rows are independent: a malformed row is reported and the others still
/// import. A duplicated SKU resolves last-row-wins and is reported.
final class CatalogCsvImporter {
  CatalogCsvImporter({required this.products, this.sellerId = 'merchant-1'});

  final ZfaStoreAdapter<StoreProduct> products;
  final String sellerId;

  Future<
    Result<
      ({
        int imported,
        List<({int row, String reason})> errors,
        List<String> conflicts,
      }),
      AppFailure
    >
  >
  import(String csv) async {
    final lines = csv
        .split('\n')
        .where((line) => line.trim().isNotEmpty)
        .toList();
    final errors = <({int row, String reason})>[];
    final conflicts = <String>[];
    if (lines.isEmpty) {
      return Ok((
        imported: 0,
        errors: errors,
        conflicts: conflicts,
      ));
    }
    final seen = <String>{};
    var imported = 0;
    for (var index = 1; index < lines.length; index++) {
      final row = index + 1;
      final cells = lines[index].split(',').map((c) => c.trim()).toList();
      if (cells.length != 5) {
        errors.add((
          row: row,
          reason: 'expected 5 columns, got ${cells.length}',
        ));
        continue;
      }
      final [sku, title, brand, category, handle] = cells;
      if (sku.isEmpty || title.isEmpty) {
        errors.add((row: row, reason: 'sku and title are required'));
        continue;
      }
      if (!seen.add(sku)) conflicts.add(sku);
      final written = await products.upsert(
        StoreProduct.fromTrusted(
          sellerId: sellerId,
          sku: sku,
          handle: handle,
          title: title,
          brand: brand,
          category: category,
          isWishlisted: false,
        ),
      );
      switch (written) {
        case Err(:final failure):
          return Err(failure);
        case Ok():
      }
      imported++;
    }
    return Ok((imported: imported, errors: errors, conflicts: conflicts));
  }
}
