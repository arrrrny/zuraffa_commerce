import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/src/infrastructure/vendure/fake_catalog.dart';
import 'package:zuraffa_commerce_example/src/presentation/localization/zc_messages.dart';

import '../support/pump_app.dart';

void main() {
  group('the message catalog', () {
    test('every locale carries every message', () {
      for (final locale in ZcLocale.values) {
        for (final message in ZcMessage.values) {
          expect(
            ZcMessages.of(locale, message),
            isNotEmpty,
            reason: '$locale/$message',
          );
        }
      }
    });

    test('only Arabic and Hebrew are right-to-left', () {
      expect(
        <ZcLocale>[
          for (final locale in ZcLocale.values)
            if (locale.isRtl) locale,
        ],
        <ZcLocale>[ZcLocale.ar, ZcLocale.he],
      );
    });

    test('each demo market tag resolves its locale', () {
      expect(ZcMessages.forLanguageTag('en-US'), ZcLocale.en);
      expect(ZcMessages.forLanguageTag('en-GB'), ZcLocale.en);
      expect(ZcMessages.forLanguageTag('de-DE'), ZcLocale.de);
      expect(ZcMessages.forLanguageTag('tr-TR'), ZcLocale.tr);
      expect(ZcMessages.forLanguageTag('ja-JP'), ZcLocale.ja);
      expect(ZcMessages.forLanguageTag('ar-AE'), ZcLocale.ar);
      expect(ZcMessages.forLanguageTag('he-IL'), ZcLocale.he);
      expect(
        ZcMessages.forLanguageTag('fr-FR'),
        ZcLocale.en,
        reason: 'an unsupported language falls back to English',
      );
    });

    test('every locale localizes the home label', () {
      final labels = <String>{
        for (final locale in ZcLocale.values)
          ZcMessages.of(locale, ZcMessage.home),
      };
      expect(labels, hasLength(ZcLocale.values.length));
    });
  });

  testWidgets('A24 every demo market re-renders strings and direction live', (
    tester,
  ) async {
    await pumpExampleApp(tester);
    expect(find.text('Home'), findsWidgets);

    // Account tab: the market dropdown stays on screen for every switch.
    await tester.tap(find.text('Account').last);
    await tester.pumpAndSettle();

    // Every market the dropdown offers, switched live in turn. Hebrew has no
    // selectable market in this demo seed, so its RTL classification is pinned
    // by the catalog test above instead of a live switch.
    for (final market in FakeCatalog.marketContexts()) {
      final label =
          '${market.currencyCode} · ${market.countryCode}'
          '${market.isRtl ? ' (RTL)' : ''}';
      final locale = ZcMessages.forLanguageTag(market.languageTag);

      await tester.tap(find.byType(DropdownButton<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();

      expect(
        find.text(ZcMessages.of(locale, ZcMessage.home)),
        findsWidgets,
        reason: '$label renders ${locale.name} strings',
      );
      final direction = tester.widget<Directionality>(
        find
            .ancestor(
              of: find.byType(NavigationBar),
              matching: find.byType(Directionality),
            )
            .first,
      );
      expect(
        direction.textDirection,
        market.isRtl ? TextDirection.rtl : TextDirection.ltr,
        reason: '$label direction',
      );
    }
  });
}
