import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../core/widgets/tenure_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/compound_interest.dart';
import 'compound_interest_form.dart';

/// The name of [c] in a list of choices.
String compoundingName(AppLocalizations l10n, Compounding c) => switch (c) {
  Compounding.yearly => l10n.compoundYearly,
  Compounding.halfYearly => l10n.compoundHalfYearly,
  Compounding.quarterly => l10n.compoundQuarterly,
  Compounding.monthly => l10n.compoundMonthly,
  Compounding.daily => l10n.compoundDaily,
};

/// The name of [c] inside a sentence ("compounded monthly").
String compoundingAdverb(AppLocalizations l10n, Compounding c) => switch (c) {
  Compounding.yearly => l10n.compoundEveryYearly,
  Compounding.halfYearly => l10n.compoundEveryHalfYearly,
  Compounding.quarterly => l10n.compoundEveryQuarterly,
  Compounding.monthly => l10n.compoundEveryMonthly,
  Compounding.daily => l10n.compoundEveryDaily,
};

ToolSummary? summariseCompoundInterest(
  CompoundInterestForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final r = evaluateCompound(form);
  if (r is! CompoundInterest) return null;
  final rate = f.plain(form.rate!);
  final period = tenureText(l10n, f, form.period!, form.unit);
  return ToolSummary(
    headline: f.currencyAmount(r.futureValue),
    detail: l10n.summaryLoan(shortMoney(f, r.amount), '$rate%', period),
    shareText: shareTextOf(l10n, l10n.toolCompoundTitle, [
      (l10n.compoundAmountLabel, f.currencyAmount(r.amount)),
      (l10n.compoundRateLabel, l10n.summaryRate(rate)),
      (l10n.periodLabel, period),
      (l10n.compoundFrequencyLabel, compoundingName(l10n, form.compounding)),
      (l10n.compoundHeroLabel, f.currencyAmount(r.futureValue)),
      (
        l10n.compoundStatInterest,
        f.currencyAmount(f.shownDifference(r.futureValue, r.amount)),
      ),
      (l10n.compoundStatEffective, f.percent(r.effectiveRate)),
    ]),
  );
}
