import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce/commerce.dart';
import 'package:zuraffa_commerce_example/app.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/market/market_table.dart';
import 'package:zuraffa_commerce_example/src/presentation/money_format.dart';

void main() {
  group('RTL (ar/he) matrix', () {
    for (final country in const <String>['AE', 'IL']) {
      final market = MarketTable.resolve(country);
      testWidgets('$country (${market.languageTag}) renders right-to-left', (
        tester,
      ) async {
        expect(market.isRtl, isTrue);
        late TextDirection seen;
        await tester.pumpWidget(
          Directionality(
            textDirection: market.isRtl ? TextDirection.rtl : TextDirection.ltr,
            child: Builder(
              builder: (context) {
                seen = Directionality.of(context);
                return const SizedBox.shrink();
              },
            ),
          ),
        );
        expect(seen, TextDirection.rtl);
      });
    }

    testWidgets('A25 the market switch flips the whole surface', (
      tester,
    ) async {
      await tester.pumpWidget(const ZuraffaCommerceExampleApp());
      await tester.pumpAndSettle();
      expect(
        Directionality.of(tester.element(find.byType(CommerceTabShell))),
        TextDirection.ltr,
      );

      await tester.tap(find.text('Account'));
      await tester.pumpAndSettle();
      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('AED · AE (RTL)').last);
      await tester.pumpAndSettle();

      expect(
        Directionality.of(tester.element(find.byType(CommerceTabShell))),
        TextDirection.rtl,
      );
      expect(
        Directionality.of(tester.element(find.byType(NavigationBar))),
        TextDirection.rtl,
      );
    });
  });

  group('multi-currency (ZfaMoney) matrix', () {
    const cases = <String, ({int minor, String rendered})>{
      'USD': (minor: 12999, rendered: '129.99'),
      'JPY': (minor: 1899, rendered: '1899'),
      'TRY': (minor: 189999, rendered: '1899.99'),
      'AED': (minor: 12999, rendered: '129.99'),
      'ILS': (minor: 12999, rendered: '129.99'),
      'EUR': (minor: 12999, rendered: '129.99'),
      'GBP': (minor: 12999, rendered: '129.99'),
    };

    for (final entry in cases.entries) {
      final money = ZfaMoney(
        amountMinor: entry.value.minor,
        currencyCode: entry.key,
      );

      test('${entry.key} renders with its ISO minor-unit exponent', () {
        expect(formatMoney(money), '${entry.value.rendered} ${entry.key}');
      });

      test('${entry.key} keeps the currency adjacent in an RTL market', () {
        final rtl = MarketTable.resolve('AE');
        final rendered = formatMoneyForMarket(money, rtl);

        expect(rendered, '${entry.key} ${entry.value.rendered}');
        expect(entry.key.allMatches(rendered), hasLength(1));
      });
    }

    test('every demo market formats in its own currency', () {
      for (final market in MarketTable.demo.values) {
        final money = ZfaMoney(
          amountMinor: 12345,
          currencyCode: market.currencyCode,
        );
        // The amount keeps its ISO exponent (JPY has none); the currency
        // token stays adjacent to it, ahead of it in an RTL market.
        final amount = formatMoney(money).split(' ').first;
        expect(
          formatMoneyForMarket(money, market),
          market.isRtl
              ? '${market.currencyCode} $amount'
              : '$amount ${market.currencyCode}',
          reason: market.countryCode,
        );
      }
    });
  });
}
