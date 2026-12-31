// ignore: unnecessary_import
import 'package:zorphy_annotation/zorphy_annotation.dart';
import 'package:zuraffa_core/zuraffa_core.dart';

part 'zuraffa_commerce_config.zorphy.dart';

/// The default market used when a caller does not name one (US market, USD).
const ZfaMarketContext zfaDefaultMarket = ZfaMarketContext(
  languageTag: 'en-US',
  countryCode: 'US',
  currencyCode: 'USD',
  timeZoneId: 'America/New_York',
  isRtl: false,
);

/// Configuration for [ZuraffaCommerceBundle].
///
/// A Zorphy value archetype: equality, `copyWith`, lenses and the wire codec
/// are generated from the fields, never hand-written.
@ZorphyValue()
abstract class $ZuraffaCommerceConfig {
  /// Locale + currency + country for the whole commerce session.
  final ZfaMarketContext initialMarket;

  /// A live Vendure Shop API endpoint.
  ///
  /// `null` means mock-first: the bundle wires the fake GraphQL transport and
  /// needs no network at all.
  final Uri? vendureEndpoint;

  /// Mock-first by default: the USD market and no network endpoint.
  ///
  /// The one-line live swap is `ZuraffaCommerceConfig(vendureEndpoint: uri)`:
  /// every other value stays identical. (Zorphy mirrors only this primary
  /// constructor into the generated class, so named constructors cannot be
  /// used here.)
  const $ZuraffaCommerceConfig({
    this.initialMarket = zfaDefaultMarket,
    this.vendureEndpoint,
  });
}
