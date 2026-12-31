import 'package:material_ui/material_ui.dart';
import 'package:zuraffa_commerce/ui.dart';

import '../../domain/domain.dart';
import '../../infrastructure/vendure/fake_catalog.dart';
import '../money_format.dart';

/// Product detail: every variant as a swatch with its stock badge.
/// Out-of-stock variants are listed but cannot be added (US2.1); prices follow
/// the active market without reloading the catalog (US2.4), and the size guide
/// renders markdown (US2.2).
class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.onAdd,
    this.variants,
    this.sizeGuideMarkdown = defaultSizeGuide,
  });

  /// The shipped size guide: a heading, a table and a note, the three markdown
  /// block shapes the PDP renders.
  static const String defaultSizeGuide = '''
## Size guide

| US | EU | CM |
|----|----|----|
| 8  | 41 | 26 |
| 9  | 42 | 27 |
| 10 | 43 | 28 |

Measure your foot at the end of the day; between sizes, go up.
''';

  final StoreProduct product;
  final void Function(StoreProduct) onAdd;

  /// The variants to show; defaults to the seeded catalog's for [product].
  final List<ProductVariant>? variants;

  /// The markdown size guide.
  final String sizeGuideMarkdown;

  @override
  Widget build(BuildContext context) {
    final market = ZfaMarketScope.maybeOf(context);
    final shown =
        variants ??
        FakeCatalog.variants()
            .where((variant) => variant.sku == product.sku)
            .toList();
    return Scaffold(
      appBar: AppBar(title: Text(product.title)),
      body: ListView(
        children: <Widget>[
          for (final variant in shown)
            ListTile(
              key: ValueKey<String>('variant-${variant.variantId}'),
              title: Text(variant.name),
              subtitle: Text(_marketPrice(variant, market)),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Chip(
                    label: Text(
                      variant.stock > 0
                          ? '${variant.stock} in stock'
                          : 'Out of stock',
                    ),
                  ),
                  if (variant.stock > 0)
                    IconButton(
                      icon: const Icon(Icons.add_shopping_cart),
                      onPressed: () => onAdd(product),
                    ),
                ],
              ),
            ),
          const Divider(),
          Padding(
            padding: const EdgeInsets.all(16),
            child: MarkdownBody(data: sizeGuideMarkdown),
          ),
        ],
      ),
    );
  }

  /// [variant]'s price in the market currency when the seed covers it,
  /// formatted for the market's direction.
  static String _marketPrice(ProductVariant variant, ZfaMarketContext? market) {
    final code = market?.currencyCode;
    final minor = code == null ? null : FakeCatalog.priceMinorByCurrency[code];
    final money = minor == null
        ? variant.price
        : ZfaMoney(amountMinor: minor, currencyCode: code!);
    return market == null
        ? formatMoney(money)
        : formatMoneyForMarket(money, market);
  }
}
