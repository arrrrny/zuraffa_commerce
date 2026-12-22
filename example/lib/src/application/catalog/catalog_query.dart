import '../../domain/domain.dart';

/// Read-only catalog queries over a seeded product and collection set.
///
/// The storefront reads its catalog through these three lookups: a
/// merchandising browse, a free-text search and a slug detail. They are pure
/// list projections, so a caller gets the same answer for the same seed on
/// every run (FR-009).
///
/// A reference slice for the example: it is exercised by its tests and
/// documents the intended catalog boundary; the storefront UI does not import
/// it yet.
final class CatalogQuery {
  CatalogQuery({required this.products, required this.collections});

  /// Every product the transport serves.
  final List<StoreProduct> products;

  /// The merchandising collections over [products].
  final List<Collection> collections;

  /// The products of [collectionId], in the collection's own order.
  ///
  /// An unknown collection is an empty shelf, never a failure: browsing a
  /// stale link must render nothing, not an error page (edge case: empty
  /// catalog / empty collection).
  List<StoreProduct> browse(String collectionId) {
    Collection? match;
    for (final collection in collections) {
      if (collection.collectionId == collectionId) {
        match = collection;
        break;
      }
    }
    if (match == null) return const <StoreProduct>[];
    final byKey = <String, StoreProduct>{
      for (final product in products)
        '${product.sellerId}/${product.sku}': product,
    };
    return <StoreProduct>[
      for (final key in match.productKeys)
        if (byKey[key] != null) byKey[key]!,
    ];
  }

  /// Every product whose title contains [term], case-insensitively.
  ///
  /// A term that matches nothing is an empty result, never an error
  /// (US1 scenario 2).
  List<StoreProduct> search(String term) {
    final needle = term.toLowerCase();
    return <StoreProduct>[
      for (final product in products)
        if (product.title.toLowerCase().contains(needle)) product,
    ];
  }

  /// The product whose handle is exactly [slug], or null.
  ///
  /// Handles are lower-case by construction, so the match is case-sensitive:
  /// `Trail-Runner` is not a product, and a detail route never silently
  /// resolves to a different one (edge case: unknown slug).
  StoreProduct? bySlug(String slug) {
    for (final product in products) {
      if (product.handle == slug) return product;
    }
    return null;
  }
}
