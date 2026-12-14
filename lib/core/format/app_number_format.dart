import 'package:intl/intl.dart';

import 'currency_data.dart';
import 'format_locale.dart';
import 'number_codec.dart';
import 'number_style.dart';

const String _minus = '−';

/// Immutable number formatting built from the user's settings and the device
/// locale. Pure Dart. All output uses Latin digits; signs are decided from the
/// value, never from the formatted text.
class AppNumberFormat {
  AppNumberFormat._({
    required this.intlLocale,
    required this.decimalSeparator,
    required this.groupSeparator,
    required this.indianGrouping,
    required this.currencyCode,
    required this.currencySymbol,
    required this.currencyDigits,
    required this.amountDecimals,
    required this.symbolBefore,
    required this.symbolSpace,
  });

  /// Builds the format for a [deviceLocale] tag (`en-GB`, `mr_IN`, ...).
  factory AppNumberFormat.resolve({
    required String deviceLocale,
    NumberStyle style = NumberStyle.auto,
    CurrencyChoice currency = CurrencyChoice.auto,
    int? decimals,
  }) {
    final locale = style.intlLocale ?? resolveFormatLocale(deviceLocale);

    // Separators, read from intl's own output so they always match it.
    final sample = NumberFormat.decimalPatternDigits(
      locale: locale,
      decimalDigits: 1,
    ).format(1234567.5);
    final marks = sample.replaceAll(RegExp('[0-9]'), '');
    final decimal = marks.isEmpty ? '.' : marks[marks.length - 1];
    final group = marks.length > 1 ? marks[0] : ',';
    final indian = sample.indexOf(group) == 2;

    final String? code = switch (currency.kind) {
      CurrencyKind.none => null,
      CurrencyKind.auto => autoCurrencyFor(deviceLocale),
      CurrencyKind.code => currency.code,
    };
    final info = currencyByCode(code);
    final currencyDigits = info?.digits ?? 2;

    final symbol = info?.symbol;
    var before = true;
    var space = '';
    if (symbol != null) {
      // Position and spacing from the locale's own currency pattern.
      final probe = NumberFormat.currency(
        locale: locale,
        symbol: 'Q',
        decimalDigits: 0,
      ).format(1);
      before = probe.startsWith('Q');
      final m = RegExp(r'Q(\s)|(\s)Q').firstMatch(probe);
      space = m?.group(1) ?? m?.group(2) ?? '';
      // Letter symbols (CHF, CA$...) read better with a space.
      if (space.isEmpty && RegExp(r'[A-Za-z]$').hasMatch(symbol) && before) {
        space = ' ';
      }
    }

    return AppNumberFormat._(
      intlLocale: locale,
      decimalSeparator: decimal,
      groupSeparator: group,
      indianGrouping: indian,
      currencyCode: info?.code,
      currencySymbol: symbol,
      currencyDigits: currencyDigits,
      amountDecimals: decimals ?? currencyDigits,
      symbolBefore: before,
      symbolSpace: space,
    );
  }

  /// The intl locale used for formatting (e.g. `en_IN`).
  final String intlLocale;
  final String decimalSeparator;
  final String groupSeparator;
  final bool indianGrouping;

  /// The resolved currency, or `null` when no symbol is shown.
  final String? currencyCode;
  final String? currencySymbol;

  /// Standard fraction digits of the currency (2 when there is none).
  final int currencyDigits;

  /// Decimals used for amounts.
  final int amountDecimals;
  final bool symbolBefore;
  final String symbolSpace;

  /// Symbol and its spacing to put before a number (`$`, `CHF `), or `null`
  /// when there is no currency or the symbol goes after the number.
  String? get currencyPrefix => currencySymbol != null && symbolBefore
      ? '$currencySymbol$symbolSpace'
      : null;

  /// Spacing and symbol to put after a number (` €`), or `null` when there is
  /// no currency or the symbol goes before the number.
  String? get currencySuffix => currencySymbol != null && !symbolBefore
      ? '$symbolSpace$currencySymbol'
      : null;

  NumberFormat _fixed(int digits) => NumberFormat.decimalPatternDigits(
    locale: intlLocale,
    decimalDigits: digits,
  );

  /// Codec for the number input field in this style.
  NumberCodec get codec => NumberCodec(
    decimalSeparator: decimalSeparator,
    groupSeparator: groupSeparator,
    indianGrouping: indianGrouping,
  );

  // ------------------------------------------------------------ formatting

  /// `1,234.50`. Negative values get `−`; values that round to zero get none.
  String amount(num value, {int? decimals}) {
    final d = decimals ?? amountDecimals;
    if (!value.isFinite) return '–';
    final body = _fixed(d).format(value.abs());
    return _roundsToZero(value, d) || value >= 0 ? body : '$_minus$body';
  }

  /// `$1,234.50` (symbol position and spacing follow the style).
  String currencyAmount(num value, {int? decimals}) {
    if (!value.isFinite) return '–';
    final d = decimals ?? amountDecimals;
    final body = _fixed(d).format(value.abs());
    final text = _withSymbol(body);
    return _roundsToZero(value, d) || value >= 0 ? text : '$_minus$text';
  }

  /// `+250.00` / `−100.00`; zero has no sign. With [withCurrency] the symbol
  /// is added (`+$250.00`).
  String signedAmount(num value, {int? decimals, bool withCurrency = false}) {
    if (!value.isFinite) return '–';
    final d = decimals ?? amountDecimals;
    var body = _fixed(d).format(value.abs());
    if (withCurrency) body = _withSymbol(body);
    if (_roundsToZero(value, d)) return body;
    return '${value < 0 ? _minus : '+'}$body';
  }

  /// `+12.50%` / `−3.10%`; zero (after rounding) has no sign.
  String signedPercent(num value, {int decimals = 2}) {
    if (!value.isFinite) return '–';
    final body = '${_fixed(decimals).format(value.abs())}%';
    if (_roundsToZero(value, decimals)) return body;
    return '${value < 0 ? _minus : '+'}$body';
  }

  /// `12.50%` (no sign for positive values).
  String percent(num value, {int decimals = 2}) {
    if (!value.isFinite) return '–';
    final body = '${_fixed(decimals).format(value.abs())}%';
    return _roundsToZero(value, decimals) || value >= 0 ? body : '$_minus$body';
  }

  /// `1.250×`.
  String multiplier(num value, {int decimals = 3}) {
    if (!value.isFinite) return '–';
    return '${_fixed(decimals).format(value)}×';
  }

  /// Up to [maxDecimals] decimals, no trailing zeros: `10`, `2.5`, `3.1416`.
  String plain(num value, {int maxDecimals = 4}) {
    if (!value.isFinite) return '–';
    final f = NumberFormat.decimalPattern(intlLocale)
      ..minimumFractionDigits = 0
      ..maximumFractionDigits = maxDecimals;
    final text = f.format(value.abs());
    if (_roundsToZero(value, maxDecimals) || value >= 0) return text;
    return '$_minus$text';
  }

  /// [total] − [part] as they are shown, so the three figures on screen add up.
  double shownDifference(num total, num part) {
    double shown(num v) => double.parse(v.toStringAsFixed(amountDecimals));
    return shown(total) - shown(part);
  }

  /// Parses text in this style (see [NumberCodec.parse]).
  double? parse(String text) => codec.parse(text);

  String _withSymbol(String body) {
    final s = currencySymbol;
    if (s == null) return body;
    return symbolBefore ? '$s$symbolSpace$body' : '$body$symbolSpace$s';
  }

  /// True when [value] shows as zero with [digits] decimals. Decided from the
  /// number, not from formatted text.
  static bool _roundsToZero(num value, int digits) =>
      double.tryParse(value.abs().toStringAsFixed(digits)) == 0;

  @override
  bool operator ==(Object other) =>
      other is AppNumberFormat &&
      other.intlLocale == intlLocale &&
      other.currencyCode == currencyCode &&
      other.amountDecimals == amountDecimals;

  @override
  int get hashCode => Object.hash(intlLocale, currencyCode, amountDecimals);
}
