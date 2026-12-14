import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/proportion.dart' as domain;
import 'rule_of_three_form.dart';

ToolSummary? summariseRuleOfThree(
  RuleOfThreeForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final r = domain.solve(form.a, form.b, form.c, form.d);
  if (r is! domain.ProportionSolved) return null;
  String name(domain.ProportionTerm t) => switch (t) {
    domain.ProportionTerm.a => l10n.ruleTermA,
    domain.ProportionTerm.b => l10n.ruleTermB,
    domain.ProportionTerm.c => l10n.ruleTermC,
    domain.ProportionTerm.d => l10n.ruleTermD,
  };
  String text(domain.ProportionTerm t) =>
      f.plain(t == r.missing ? r.value : form.valueOf(t)!, maxDecimals: 6);
  final proportion = l10n.ruleProportion(
    text(domain.ProportionTerm.a),
    text(domain.ProportionTerm.b),
    text(domain.ProportionTerm.c),
    text(domain.ProportionTerm.d),
  );
  return ToolSummary(
    headline: l10n.summaryEquals(name(r.missing), text(r.missing)),
    detail: proportion,
    shareText: shareTextOf(l10n, l10n.toolRuleOfThreeTitle, [
      for (final t in domain.ProportionTerm.values)
        if (t != r.missing) (name(t), text(t)),
      (l10n.ruleTermSolved(name(r.missing)), text(r.missing)),
    ]),
  );
}
