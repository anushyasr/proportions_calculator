import '../../l10n/app_localizations.dart';
import '../app_info.dart';
import '../format/app_number_format.dart';

/// One calculation in words, formatted with the current settings.
class ToolSummary {
  const ToolSummary({
    required this.headline,
    required this.detail,
    required this.shareText,
  });

  /// The main result, e.g. `$8,678.23 / month`.
  final String headline;

  /// The key inputs on one line.
  final String detail;

  /// The multi-line text that is shared or copied.
  final String shareText;
}

/// The title, one `label: value` line each, then the app's name.
String shareTextOf(
  AppLocalizations l10n,
  String title,
  List<(String, String)> lines,
) => [
  title,
  for (final (label, value) in lines) l10n.shareLine(label, value),
  l10n.shareFooter(appName),
].join('\n');

/// Money for a one-line summary: no decimals when the amount is whole.
String shortMoney(AppNumberFormat f, double v) =>
    f.currencyAmount(v, decimals: v == v.roundToDouble() ? 0 : null);
