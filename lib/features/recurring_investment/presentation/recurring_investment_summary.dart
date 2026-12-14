import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../core/widgets/tenure_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/recurring_investment.dart';
import 'recurring_investment_form.dart';

ToolSummary? summariseRecurringInvestment(
  RecurringInvestmentForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final r = evaluateRecurring(form);
  if (r is! RecurringInvestment) return null;
  final rate = f.plain(form.annualReturn!);
  final period = tenureText(l10n, f, form.period!, form.unit);
  final stepUp = form.stepUp ?? 0;
  final lumpSum = form.lumpSum ?? 0;
  return ToolSummary(
    headline: f.currencyAmount(r.futureValue),
    detail: l10n.summaryLoan(
      l10n.sipPerMonth(shortMoney(f, form.monthly!)),
      '$rate%',
      period,
    ),
    shareText: shareTextOf(l10n, l10n.toolSipTitle, [
      (l10n.sipMonthlyLabel, f.currencyAmount(form.monthly!)),
      (l10n.sipRateLabel, l10n.summaryRate(rate)),
      (l10n.periodLabel, period),
      if (stepUp > 0) (l10n.sipStepUpLabel, '${f.plain(stepUp)}%'),
      if (lumpSum > 0) (l10n.sipLumpLabel, f.currencyAmount(lumpSum)),
      (
        l10n.sipTimingLabel,
        form.timing == PaymentTiming.start
            ? l10n.sipTimingStart
            : l10n.sipTimingEnd,
      ),
      (l10n.sipHeroLabel, f.currencyAmount(r.futureValue)),
      (l10n.sipStatInvested, f.currencyAmount(r.invested)),
      (
        l10n.sipStatGains,
        f.currencyAmount(f.shownDifference(r.futureValue, r.invested)),
      ),
      if (stepUp > 0) (l10n.sipStatFinal, f.currencyAmount(r.finalMonthly)),
    ]),
  );
}
