import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/percentage.dart';
import 'percentage_form.dart';

/// A result in words and numbers, shared by the screen and the summary so
/// they always agree.
class PercentageText {
  PercentageText(
    PercentageForm form,
    Percentage r,
    AppLocalizations l10n,
    AppNumberFormat f,
  ) {
    // Results follow the decimals setting, without trailing zeros.
    String out(double v) => f.plain(v, maxDecimals: f.amountDecimals);
    final x = f.plain(form.x!);
    final y = f.plain(form.y!);
    switch (form.mode) {
      case PercentageMode.of:
        label = l10n.pctResultLabel;
        value = out(r.result);
        sentence = l10n.pctSentenceOf(x, y, value);
      case PercentageMode.asPercentOf:
        label = l10n.pctPercentResultLabel;
        value = '${out(r.result)}%';
        sentence = l10n.pctSentenceAs(x, y, value);
      case PercentageMode.change:
        label = l10n.pctResultLabel;
        value = out(r.result);
        sentence = form.subtract
            ? l10n.pctSentenceSubtract(x, y, value)
            : l10n.pctSentenceAdd(x, y, value);
        stats.add((
          form.subtract ? l10n.pctStatTaken : l10n.pctStatAdded,
          out(r.difference!),
        ));
        final before = r.before;
        if (before != null) {
          stats.add((
            form.subtract
                ? l10n.pctReverseSubtract(x, y)
                : l10n.pctReverseAdd(x, y),
            l10n.pctReverseValue(out(before)),
          ));
        }
    }
  }

  late final String label;
  late final String value;
  late final String sentence;

  /// Extra label and value pairs.
  final List<(String, String)> stats = [];
}

ToolSummary? summarisePercentage(
  PercentageForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final r = evaluatePercentage(form);
  if (r is! Percentage) return null;
  final t = PercentageText(form, r, l10n, f);
  return ToolSummary(
    headline: t.value,
    detail: t.sentence,
    shareText: shareTextOf(l10n, l10n.toolPercentageTitle, [
      (t.label, t.sentence),
      ...t.stats,
    ]),
  );
}
