import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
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

  testWidgets('A24 a locale switch re-renders strings and direction live', (
    tester,
  ) async {
    await pumpExampleApp(tester);
    expect(find.text('Home'), findsWidgets);

    // Account tab -> market dropdown -> Arabic market.
    await tester.tap(find.text('Account').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('AED · AE (RTL)').last);
    await tester.pumpAndSettle();

    expect(find.text('الرئيسية'), findsWidgets);
    expect(find.text('Home'), findsNothing);
    final arabicDirection = tester.widget<Directionality>(
      find
          .ancestor(
            of: find.byType(NavigationBar),
            matching: find.byType(Directionality),
          )
          .first,
    );
    expect(arabicDirection.textDirection, TextDirection.rtl);

    // Japanese: strings and direction flip back without a restart.
    await tester.tap(find.byType(DropdownButton<String>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('JPY · JP').last);
    await tester.pumpAndSettle();

    expect(find.text('ホーム'), findsWidgets);
    final japaneseDirection = tester.widget<Directionality>(
      find
          .ancestor(
            of: find.byType(NavigationBar),
            matching: find.byType(Directionality),
          )
          .first,
    );
    expect(japaneseDirection.textDirection, TextDirection.ltr);
  });
}
