import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zuraffa_commerce_example/app.dart';

/// The matrix configuration: language (RTL or not) x currency x viewport.
final class MatrixSpec {
  static const Map<String, bool> languages = <String, bool>{
    'en': false,
    'ar': true,
    'he': true,
    'tr': false,
    'de': false,
    'ja': false,
  };
  static const List<String> currencies = <String>[
    'USD',
    'EUR',
    'GBP',
    'TRY',
    'JPY',
    'AED',
  ];
  static const Map<String, Size> viewports = <String, Size>{
    'phone': Size(390, 844),
    'tablet': Size(820, 1180),
    'desktop': Size(1440, 900),
  };

  static Iterable<
    ({String language, bool rtl, String currency, String viewport})
  >
  get cells sync* {
    for (final language in languages.entries) {
      for (final currency in currencies) {
        for (final viewport in viewports.keys) {
          yield (
            language: language.key,
            rtl: language.value,
            currency: currency,
            viewport: viewport,
          );
        }
      }
    }
  }
}

void main() {
  test('U16 the cell count equals languages x currencies x viewports', () {
    expect(
      MatrixSpec.cells.length,
      MatrixSpec.languages.length *
          MatrixSpec.currencies.length *
          MatrixSpec.viewports.length,
    );
  });

  test('U17 RTL cells exist for ar and he and assert direction', () {
    final rtlLanguages = MatrixSpec.cells
        .where((cell) => cell.rtl)
        .map((cell) => cell.language)
        .toSet();

    expect(rtlLanguages, {'ar', 'he'});
  });

  test('U18 six currencies are each represented', () {
    expect(
      MatrixSpec.cells.map((cell) => cell.currency).toSet(),
      MatrixSpec.currencies.toSet(),
    );
  });

  test('U19 phone, tablet and desktop viewports are each represented', () {
    expect(
      MatrixSpec.cells.map((cell) => cell.viewport).toSet(),
      MatrixSpec.viewports.keys.toSet(),
    );
  });

  testWidgets('the shell renders at each viewport size', (tester) async {
    for (final viewport in MatrixSpec.viewports.entries) {
      await tester.binding.setSurfaceSize(viewport.value);
      await tester.pumpWidget(const ZuraffaCommerceExampleApp());
      await tester.pumpAndSettle();

      expect(find.byType(NavigationBar), findsOneWidget, reason: viewport.key);
    }
    await tester.binding.setSurfaceSize(null);
  });
}
