import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/position_size.dart' as domain;
import 'position_size_form.dart';

ToolSummary? summarisePositionSize(
  PositionSizeForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final r = domain.calculatePositionSize(
    account: form.account,
    riskValue: form.risk,
    riskIsPercent: form.riskIsPercent,
    entry: form.entry,
    stop: form.stop,
    target: form.target,
    fractional: form.fractional,
  );
  if (r is! domain.PositionSize) return null;
  final units = l10n.unitsCount(r.units, f.plain(r.units));
  final risk = form.riskIsPercent
      ? '${f.plain(form.risk!)}%'
      : f.currencyAmount(form.risk!);
  final ratio = r.riskReward;
  return ToolSummary(
    headline: units,
    detail: l10n.summaryPosition(
      shortMoney(f, form.account!),
      risk,
      shortMoney(f, form.entry!),
      shortMoney(f, form.stop!),
    ),
    shareText: shareTextOf(l10n, l10n.toolPositionSizeTitle, [
      (l10n.psAccountLabel, f.currencyAmount(form.account!)),
      (l10n.psRiskLabel, risk),
      (l10n.psEntryLabel, f.currencyAmount(form.entry!)),
      (l10n.psStopLabel, f.currencyAmount(form.stop!)),
      if (ratio != null) ...[
        (l10n.summaryTargetPrice, f.currencyAmount(form.target!)),
        (
          l10n.psStatRewardRisk,
          l10n.psRewardRiskValue(f.amount(ratio, decimals: 2)),
        ),
      ],
      (l10n.psHeroLabel, units),
      (l10n.psStatValue, f.currencyAmount(r.positionValue)),
      (l10n.psStatRisk, f.currencyAmount(r.actualRisk)),
    ]),
  );
}
