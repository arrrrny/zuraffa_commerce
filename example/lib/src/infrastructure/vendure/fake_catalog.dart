import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant;
import 'package:zuraffa_commerce_example/src/domain/domain.dart';

/// Deterministic, Shopify-style seeded catalog served by the fake transport.
///
/// Two sellers, six currencies (USD, EUR, GBP, TRY, JPY, AED) and stable ids:
/// every call returns equal values, so scenario tests are reproducible (FR-012,
/// FR-013).
abstract final class FakeCatalog {
  /// The currencies the seed prices cover, in display order:
  /// (code, languageTag, country, timeZone, rtl).
  static const List<(String, String, String, String, bool)> markets =
      <(String, String, String, String, bool)>[
        ('USD', 'en-US', 'US', 'America/New_York', false),
        ('EUR', 'de-DE', 'DE', 'Europe/Berlin', false),
        ('GBP', 'en-GB', 'GB', 'Europe/London', false),
        ('TRY', 'tr-TR', 'TR', 'Europe/Istanbul', false),
        ('JPY', 'ja-JP', 'JP', 'Asia/Tokyo', false),
        ('AED', 'ar-AE', 'AE', 'Asia/Dubai', true),
      ];

  /// One market context per currency.
  static List<ZfaMarketContext> marketContexts() => <ZfaMarketContext>[
    for (final market in markets)
      ZfaMarketContext(
        languageTag: market.$2,
        countryCode: market.$3,
        timeZoneId: market.$4,
        currencyCode: market.$1,
        isRtl: market.$5,
      ),
  ];

  /// The two seeded sellers.
  static const List<String> sellerIds = <String>[
    'acme-outdoors',
    'nordic-trail',
  ];

  /// Minor-unit prices per currency for the seed (integer minor units).
  static const Map<String, int> priceMinorByCurrency = <String, int>{
    'USD': 12999,
    'EUR': 11999,
    'GBP': 10499,
    'TRY': 189999, // kuruş
    'JPY': 1899, // yen: zero-decimal currency
    'AED': 47999, // fils
  };

  static const List<String> productTitles = <String>[
    'Trail Runner',
    'Summit Boot',
    'Ridge Sandal',
    'Alpine Jacket',
    'Canyon Pack',
    'River Shorts',
  ];

  /// The seeded products: alternating sellers, stable (sellerId, sku) pairs.
  static List<StoreProduct> products() => <StoreProduct>[
    for (var i = 0; i < productTitles.length; i++)
      StoreProduct.fromTrusted(
        sellerId: sellerIds[i % sellerIds.length],
        sku: 'SKU-${(i + 1).toString().padLeft(3, '0')}',
        handle: productTitles[i].toLowerCase().replaceAll(' ', '-'),
        title: productTitles[i],
        brand: i.isEven ? 'Acme Outdoors' : 'Nordic Trail',
        category: i < 3 ? 'shoes' : 'apparel',
        isWishlisted: false,
      ),
  ];

  /// Merchandising collections over the seeded products.
  ///
  /// A product key is 'sellerId/sku' - the composite identity of `StoreProduct`.
  static List<Collection> collections() => <Collection>[
    for (final category in <String>['shoes', 'apparel'])
      Collection.fromTrusted(
        collectionId: category,
        title: category == 'shoes' ? 'Shoes' : 'Apparel',
        slug: category,
        productKeys: <String>[
          for (final product in products())
            if (product.category == category)
              '${product.sellerId}/${product.sku}',
        ],
      ),
  ];

  /// One variant per product per currency - the six-currency price matrix.
  static List<ProductVariant> variants() => <ProductVariant>[
    for (final product in products())
      for (final entry in priceMinorByCurrency.entries)
        ProductVariant.fromTrusted(
          sellerId: product.sellerId,
          sku: product.sku,
          variantId: '${product.sku}-${entry.key}',
          name: '${product.title} (${entry.key})',
          price: ZfaMoney(amountMinor: entry.value, currencyCode: entry.key),
          stock: product.sku.endsWith('1') ? 0 : 12,
        ),
  ];
}
