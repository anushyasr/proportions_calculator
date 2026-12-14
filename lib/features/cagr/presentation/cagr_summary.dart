import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../core/widgets/tenure_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/cagr.dart';
import 'cagr_form.dart';

ToolSummary? summariseCagr(
  CagrForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final r = evaluateCagr(form);
  if (r is! Cagr) return null;
  final rate = f.signedPercent(r.rate);
  final period = tenureText(l10n, f, form.period!, form.unit);
  return ToolSummary(
    headline: l10n.cagrHeadline(rate),
    detail: l10n.summaryPair(
      l10n.summaryArrow(shortMoney(f, r.start), shortMoney(f, r.end)),
      period,
    ),
    shareText: shareTextOf(l10n, l10n.toolCagrTitle, [
      (l10n.cagrStartLabel, f.currencyAmount(r.start)),
      (l10n.cagrEndLabel, f.currencyAmount(r.end)),
      (l10n.periodLabel, period),
      (l10n.toolCagrTitle, rate),
      (l10n.cagrStatTotal, f.signedPercent(r.totalGrowth)),
      (l10n.cagrStatChange, f.signedAmount(r.change, withCurrency: true)),
      (l10n.cagrStatMultiple, f.multiplier(r.multiple, decimals: 2)),
    ]),
  );
}
