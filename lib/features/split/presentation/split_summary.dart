import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/split.dart' as domain;
import 'split_form.dart';

ToolSummary? summariseSplit(
  SplitForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final percent = form.mode == SplitMode.percent;
  final total = form.total ?? 0;
  final r = percent
      ? domain.byPercent(total, form.values)
      : domain.byRatio(total, form.values);
  // The screen shows no result when the percents pass 100.
  if (r is! domain.SplitResult || (percent && r.percentSum > 100.01)) {
    return null;
  }
  return ToolSummary(
    headline: l10n.summarySplit(shortMoney(f, total), r.shares.length),
    detail: percent
        ? [for (final v in form.values) '${f.plain(v)}%'].join(' · ')
        : [for (final v in form.values) f.plain(v)].join(' : '),
    shareText: shareTextOf(l10n, l10n.toolSplitTitle, [
      (l10n.splitTotalLabel, f.currencyAmount(total)),
      for (var i = 0; i < r.shares.length; i++)
        (
          l10n.summaryShare(
            form.shares[i].name ?? l10n.splitShareDefaultName(i + 1),
            f.percent(r.shares[i].percentOfTotal),
          ),
          f.currencyAmount(r.shares[i].amountCents / 100),
        ),
      if (percent && !r.isBalanced)
        (l10n.splitUnallocated, f.percent(r.remainingPercent)),
    ]),
  );
}
