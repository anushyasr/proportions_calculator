import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../core/widgets/tenure_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/emi.dart' as domain;
import 'loan_form.dart';

ToolSummary? summariseLoan(
  LoanForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final p = form.principal;
  final rate = form.rate;
  final months = form.tenureMonths;
  if (p == null || p <= 0 || rate == null || rate < 0 || rate > 100) {
    return null;
  }
  if (months == null || months < 1 || months > domain.maxEmiMonths) {
    return null;
  }
  final r = domain.calculate(p, rate, months);
  if (r is! domain.EmiResult) return null;
  final shownRate = f.plain(rate, maxDecimals: 3);
  final tenure = tenureText(l10n, f, form.tenure!, form.unit);
  return ToolSummary(
    headline: l10n.summaryPerMonth(f.currencyAmount(r.emi)),
    detail: l10n.summaryLoan(shortMoney(f, p), '$shownRate%', tenure),
    shareText: shareTextOf(l10n, l10n.toolLoanEmiTitle, [
      (l10n.loanPrincipalLabel, f.currencyAmount(p)),
      (l10n.loanRateLabel, l10n.summaryRate(shownRate)),
      (l10n.loanTenureLabel, tenure),
      (l10n.loanHeroLabel, f.currencyAmount(r.emi)),
      (l10n.loanStatInterest, f.currencyAmount(r.totalInterest)),
    ]),
  );
}
