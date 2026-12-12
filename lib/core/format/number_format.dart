import 'package:intl/intl.dart';

/// Locale-aware number formatting helpers. Pure Dart (no Flutter import).
///
/// All helpers use the current [Intl.defaultLocale] (set from the device
/// locale in `main.dart`) unless a [locale] is given explicitly.
const String _minus = '−';

NumberFormat _fixed(int digits, String? locale) =>
    NumberFormat.decimalPatternDigits(locale: locale, decimalDigits: digits);

/// Formats an amount with 2 decimals and the locale's grouping, e.g.
/// `1,234.50` (en_US) or `25,00,000.00` (en_IN). No currency symbol.
String formatAmount(num value, {String? locale}) =>
    _fixed(2, locale).format(value);

/// Formats a percent with an explicit sign, e.g. `+12.50%` or `−3.10%`.
/// Zero (after rounding) has no sign.
String formatSignedPercent(num value, {String? locale}) {
  final body = _fixed(2, locale).format(value.abs());
  if (_roundsToZero(value, 2)) return '$body%';
  return '${value < 0 ? _minus : '+'}$body%';
}

/// Formats a signed amount, e.g. `+250.00` or `−100.00`.
String formatSignedAmount(num value, {String? locale}) {
  final body = _fixed(2, locale).format(value.abs());
  if (_roundsToZero(value, 2)) return body;
  return '${value < 0 ? _minus : '+'}$body';
}

/// Formats a multiplier with 3 decimals, e.g. `1.250×`.
String formatMultiplier(num value, {String? locale}) =>
    '${_fixed(3, locale).format(value)}×';

/// Formats a number with up to [maxDecimals] decimals and no trailing zeros,
/// e.g. `10`, `2.5`, `3.1416`.
String formatPlain(num value, {int maxDecimals = 4, String? locale}) {
  final f = NumberFormat.decimalPattern(locale)
    ..minimumFractionDigits = 0
    ..maximumFractionDigits = maxDecimals;
  final text = f.format(value);
  // Avoid "-0" for tiny negative values rounded away.
  return text == '-0' ? '0' : text;
}

/// True when [value] shows as zero with [digits] decimals. Decided from the
/// number, not the formatted text (which may use non-Latin digits).
bool _roundsToZero(num value, int digits) =>
    double.tryParse(value.abs().toStringAsFixed(digits)) == 0;
