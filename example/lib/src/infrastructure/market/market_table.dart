import 'package:zuraffa_commerce/commerce.dart';

/// The market matrix: country code -> market context.
///
/// The demo markets are filled; every other country answers the documented
/// fallback. Filling all 176 rows is data work tracked on the 003 test list
/// (U10).
abstract final class MarketTable {
  /// The documented fallback for an unsupported country.
  static const ZfaMarketContext fallback = ZfaMarketContext(
    languageTag: 'en-US',
    countryCode: 'US',
    currencyCode: 'USD',
    timeZoneId: 'America/New_York',
    isRtl: false,
  );

  /// The demo markets, one per selectable locale.
  static const Map<String, ZfaMarketContext> demo = <String, ZfaMarketContext>{
    'US': fallback,
    'DE': ZfaMarketContext(
      languageTag: 'de-DE',
      countryCode: 'DE',
      currencyCode: 'EUR',
      timeZoneId: 'Europe/Berlin',
      isRtl: false,
    ),
    'GB': ZfaMarketContext(
      languageTag: 'en-GB',
      countryCode: 'GB',
      currencyCode: 'GBP',
      timeZoneId: 'Europe/London',
      isRtl: false,
    ),
    'TR': ZfaMarketContext(
      languageTag: 'tr-TR',
      countryCode: 'TR',
      currencyCode: 'TRY',
      timeZoneId: 'Europe/Istanbul',
      isRtl: false,
    ),
    'JP': ZfaMarketContext(
      languageTag: 'ja-JP',
      countryCode: 'JP',
      currencyCode: 'JPY',
      timeZoneId: 'Asia/Tokyo',
      isRtl: false,
    ),
    'AE': ZfaMarketContext(
      languageTag: 'ar-AE',
      countryCode: 'AE',
      currencyCode: 'AED',
      timeZoneId: 'Asia/Dubai',
      isRtl: true,
    ),
    'IL': ZfaMarketContext(
      languageTag: 'he-IL',
      countryCode: 'IL',
      currencyCode: 'ILS',
      timeZoneId: 'Asia/Jerusalem',
      isRtl: true,
    ),
  };

  /// Resolves [countryCode] (ISO-3166-1 alpha-2), falling back when unknown.
  static ZfaMarketContext resolve(String countryCode) =>
      demo[countryCode.toUpperCase()] ?? fallback;

  /// Whether [countryCode] is written right-to-left.
  static bool isRtl(String countryCode) => resolve(countryCode).isRtl;
}
