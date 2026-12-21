/// The locales the storefront demo can switch between live.
///
/// The fleet's Shad catalog localizes component chrome; these are the app's
/// own surface strings, one row per locale, so switching a market re-renders
/// every label from a lookup instead of restarting the app.
enum ZcLocale { en, tr, de, ar, he, ja }

/// The app strings the shell renders.
enum ZcMessage {
  home,
  search,
  cart,
  dashboard,
  account,
  emptyCart,
  beginCheckout,
  checkout,
  total,
}

extension ZcLocaleX on ZcLocale {
  /// Whether this language is written right-to-left.
  bool get isRtl => this == ZcLocale.ar || this == ZcLocale.he;

  /// The BCP-47 language subtag (`en`, `tr`, …).
  String get languageTag => name;
}

/// The localized app strings.
abstract final class ZcMessages {
  static const Map<ZcLocale, Map<ZcMessage, String>> _catalog =
      <ZcLocale, Map<ZcMessage, String>>{
        ZcLocale.en: <ZcMessage, String>{
          ZcMessage.home: 'Home',
          ZcMessage.search: 'Search',
          ZcMessage.cart: 'Cart',
          ZcMessage.dashboard: 'Dashboard',
          ZcMessage.account: 'Account',
          ZcMessage.emptyCart: 'Your cart is empty',
          ZcMessage.beginCheckout: 'Begin checkout',
          ZcMessage.checkout: 'Checkout',
          ZcMessage.total: 'Total',
        },
        ZcLocale.tr: <ZcMessage, String>{
          ZcMessage.home: 'Ana Sayfa',
          ZcMessage.search: 'Ara',
          ZcMessage.cart: 'Sepet',
          ZcMessage.dashboard: 'Panel',
          ZcMessage.account: 'Hesap',
          ZcMessage.emptyCart: 'Sepetiniz boş',
          ZcMessage.beginCheckout: 'Ödemeye başla',
          ZcMessage.checkout: 'Ödeme',
          ZcMessage.total: 'Toplam',
        },
        ZcLocale.de: <ZcMessage, String>{
          ZcMessage.home: 'Start',
          ZcMessage.search: 'Suche',
          ZcMessage.cart: 'Warenkorb',
          ZcMessage.dashboard: 'Übersicht',
          ZcMessage.account: 'Konto',
          ZcMessage.emptyCart: 'Dein Warenkorb ist leer',
          ZcMessage.beginCheckout: 'Zur Kasse',
          ZcMessage.checkout: 'Kasse',
          ZcMessage.total: 'Summe',
        },
        ZcLocale.ar: <ZcMessage, String>{
          ZcMessage.home: 'الرئيسية',
          ZcMessage.search: 'بحث',
          ZcMessage.cart: 'السلة',
          ZcMessage.dashboard: 'لوحة التحكم',
          ZcMessage.account: 'الحساب',
          ZcMessage.emptyCart: 'سلتك فارغة',
          ZcMessage.beginCheckout: 'ابدأ الدفع',
          ZcMessage.checkout: 'الدفع',
          ZcMessage.total: 'الإجمالي',
        },
        ZcLocale.he: <ZcMessage, String>{
          ZcMessage.home: 'בית',
          ZcMessage.search: 'חיפוש',
          ZcMessage.cart: 'עגלה',
          ZcMessage.dashboard: 'לוח בקרה',
          ZcMessage.account: 'חשבון',
          ZcMessage.emptyCart: 'העגלה שלך ריקה',
          ZcMessage.beginCheckout: 'התחל תשלום',
          ZcMessage.checkout: 'תשלום',
          ZcMessage.total: 'סה״כ',
        },
        ZcLocale.ja: <ZcMessage, String>{
          ZcMessage.home: 'ホーム',
          ZcMessage.search: '検索',
          ZcMessage.cart: 'カート',
          ZcMessage.dashboard: 'ダッシュボード',
          ZcMessage.account: 'アカウント',
          ZcMessage.emptyCart: 'カートは空です',
          ZcMessage.beginCheckout: 'レジに進む',
          ZcMessage.checkout: 'レジ',
          ZcMessage.total: '合計',
        },
      };

  /// [message] in [locale].
  static String of(ZcLocale locale, ZcMessage message) =>
      _catalog[locale]![message]!;

  /// The locale for a BCP-47 [languageTag], falling back to English.
  static ZcLocale forLanguageTag(String languageTag) {
    final language = languageTag.split('-').first.toLowerCase();
    return ZcLocale.values.firstWhere(
      (locale) => locale.languageTag == language,
      orElse: () => ZcLocale.en,
    );
  }
}
