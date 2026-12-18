import 'package:zuraffa_commerce/commerce.dart'
    hide Collection, Order, ProductVariant;

/// Formats [money] for display, honoring the currency's minor-unit digits.
///
/// JPY has zero decimals, USD/TRY two: the digits come from the ISO-4217
/// table in `zuraffa_core`, so the amount is never rendered with a made-up
/// exponent. Pure integer math - no doubles anywhere.
String formatMoney(ZfaMoney money) {
  final digits = money.minorUnitDigits;
  final factor = _pow10(digits);
  // Split the sign first: `~/` truncates toward zero while `%` is
  // non-negative, so -499 would otherwise render as -4.01, not -4.99.
  final sign = money.amountMinor < 0 ? '-' : '';
  final magnitude = money.amountMinor.abs();
  final whole = magnitude ~/ factor;
  if (digits == 0) return '$sign$whole ${money.currencyCode}';
  final fraction = (magnitude % factor).toString().padLeft(digits, '0');
  return '$sign$whole.$fraction ${money.currencyCode}';
}

int _pow10(int digits) {
  var result = 1;
  for (var i = 0; i < digits; i++) {
    result *= 10;
  }
  return result;
}
