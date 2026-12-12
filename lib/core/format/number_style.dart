/// How numbers are written. [auto] follows the device locale.
enum NumberStyle {
  auto(null),
  us('en_US'),
  indian('en_IN'),
  german('de_DE'),
  french('fr_FR'),
  swiss('de_CH');

  const NumberStyle(this.intlLocale);

  /// The fixed intl locale behind this style (`null` for [auto]).
  final String? intlLocale;

  /// Example shown in the picker. Not localised: it is the style itself.
  String get example => switch (this) {
    auto => '',
    us => '1,234,567.89',
    indian => '12,34,567.89',
    german => '1.234.567,89',
    french => '1 234 567,89',
    swiss => "1'234'567.89",
  };

  static NumberStyle parse(String? name) {
    for (final s in values) {
      if (s.name == name) return s;
    }
    return auto;
  }
}

/// The currency setting: [auto] (from the device region), [none], or a
/// specific ISO 4217 [code].
class CurrencyChoice {
  const CurrencyChoice._(this.kind, this.code);
  static const auto = CurrencyChoice._(CurrencyKind.auto, null);
  static const none = CurrencyChoice._(CurrencyKind.none, null);
  const CurrencyChoice.code(String this.code) : kind = CurrencyKind.code;

  final CurrencyKind kind;
  final String? code;

  /// Storage form: `auto`, `none` or the code.
  String get storage => switch (kind) {
    CurrencyKind.auto => 'auto',
    CurrencyKind.none => 'none',
    CurrencyKind.code => code!,
  };

  @override
  bool operator ==(Object other) =>
      other is CurrencyChoice && other.kind == kind && other.code == code;

  @override
  int get hashCode => Object.hash(kind, code);
}

enum CurrencyKind { auto, none, code }
