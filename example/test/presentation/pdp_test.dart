import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/ui.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/domain/domain.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';

Future<void> _pumpPdp(
  WidgetTester tester, {
  required StoreProduct product,
  ZfaMarketContext? market,
  List<ProductVariant>? variants,
}) async {
  final screen = MaterialApp(
    home: ProductDetailScreen(
      product: product,
      onAdd: (_) {},
      variants: variants,
    ),
  );
  await tester.pumpWidget(
    market == null ? screen : ZfaMarketScope(market: market, child: screen),
  );
  await tester.pumpAndSettle();
}

void main() {
  final markets = FakeCatalog.marketContexts();
  final us = markets.first;

  testWidgets('A5/U8 an out-of-stock variant exposes no add action', (
    tester,
  ) async {
    final soldOut = FakeCatalog.products().first; // SKU-001: every variant 0
    await _pumpPdp(tester, product: soldOut, market: us);

    expect(find.byIcon(Icons.add_shopping_cart), findsNothing);
    expect(find.text('Out of stock'), findsWidgets);
  });

  testWidgets('A5/U8 an in-stock variant has a badge and an add action', (
    tester,
  ) async {
    final inStock = FakeCatalog.products()[2]; // SKU-003: stock 12
    await _pumpPdp(tester, product: inStock, market: us);

    expect(find.byIcon(Icons.add_shopping_cart), findsWidgets);
    expect(find.text('12 in stock'), findsWidgets);
  });

  testWidgets('A6 markdown size-guide blocks appear in the tree', (
    tester,
  ) async {
    await _pumpPdp(tester, product: FakeCatalog.products()[2], market: us);

    expect(find.textContaining('Size guide', findRichText: true), findsWidgets);
    expect(
      find.textContaining('Measure your foot', findRichText: true),
      findsWidgets,
    );
  });

  testWidgets('without a market scope each variant keeps its own currency', (
    tester,
  ) async {
    await _pumpPdp(tester, product: FakeCatalog.products()[2]);

    expect(find.textContaining('129.99 USD'), findsWidgets);
    expect(find.textContaining('1899 JPY'), findsWidgets);
  });

  testWidgets('A8 a market change re-prices the PDP without reloading', (
    tester,
  ) async {
    final product = FakeCatalog.products()[2];
    final variants = FakeCatalog.variants()
        .where((variant) => variant.sku == product.sku)
        .toList();
    await _pumpPdp(tester, product: product, market: us, variants: variants);
    final tileCount = find.byType(ListTile).evaluate().length;
    expect(find.textContaining('129.99 USD'), findsWidgets);

    await _pumpPdp(
      tester,
      product: product,
      market: markets[4], // JPY
      variants: variants,
    );

    expect(find.textContaining('1899 JPY'), findsWidgets);
    expect(find.textContaining('129.99 USD'), findsNothing);
    expect(
      find.byType(ListTile).evaluate().length,
      tileCount,
      reason: 'the same variant data renders; only the price projection moved',
    );
  });

  testWidgets('U a market without a seeded price uses the variant price', (
    tester,
  ) async {
    const unseeded = ZfaMarketContext.fromTrusted(
      languageTag: 'de-CH',
      countryCode: 'CH',
      currencyCode: 'CHF',
      timeZoneId: 'Europe/Zurich',
      isRtl: false,
    );
    await _pumpPdp(
      tester,
      product: FakeCatalog.products()[2],
      market: unseeded,
    );

    expect(find.textContaining('129.99 USD'), findsWidgets);
  });

  testWidgets('U without a market scope prices use the variant currency', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(
          product: FakeCatalog.products()[2],
          onAdd: (_) {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.textContaining('USD'), findsWidgets);
  });

  testWidgets(
    'A8/U19 a market the seed does not price keeps the variant price',
    (tester) async {
      final chf = ZfaMarketContext(
        languageTag: 'de-CH',
        countryCode: 'CH',
        timeZoneId: 'Europe/Zurich',
        currencyCode: 'CHF',
        isRtl: false,
      );
      await _pumpPdp(tester, product: FakeCatalog.products()[2], market: chf);

      expect(find.textContaining('USD'), findsWidgets);
      expect(find.textContaining('CHF'), findsNothing);
    },
  );
}
