import 'package:intl/intl.dart';

/// Turns a device locale tag (e.g. `mr-IN`, `en_US`) into the intl locale used
/// for number formatting. Pure Dart.
///
/// - Locales whose digits are Latin (0–9) are kept, so grouping and decimal
///   style follow the device (`en_IN`, `de_DE`, ...).
/// - Locales with native digits (Marathi, Bengali, Arabic, ...) use
///   `en_<COUNTRY>` when intl supports it, otherwise `en`.
/// - Locales intl does not support fall back to `en`. Never throws.
///
/// "Uses Latin digits" is detected by formatting `0` with the locale.
String resolveFormatLocale(String deviceTag) {
  try {
    final canonical = Intl.canonicalizedLocale(deviceTag);
    final verified = Intl.verifiedLocale(
      canonical,
      NumberFormat.localeExists,
      onFailure: (_) => 'en',
    );
    if (verified == null || !_usesLatinDigits(verified)) {
      return _englishFor(deviceTag);
    }
    return verified;
  } catch (_) {
    return 'en';
  }
}

bool _usesLatinDigits(String locale) =>
    NumberFormat.decimalPattern(locale).format(0) == '0';

String _englishFor(String tag) {
  final parts = tag.split(RegExp('[-_]'));
  for (final p in parts.skip(1)) {
    if (RegExp(r'^[A-Za-z]{2}$').hasMatch(p)) {
      final candidate = 'en_${p.toUpperCase()}';
      if (NumberFormat.localeExists(candidate)) return candidate;
    }
  }
  return 'en';
}
