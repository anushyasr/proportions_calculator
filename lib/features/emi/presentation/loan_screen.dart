import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/choice_segment.dart';
import '../../../core/widgets/donut_chart.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/result_hero.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/emi.dart' as domain;
import 'loan_form.dart';
import 'loan_schedule.dart';

/// Loan instalment (EMI): the monthly payment, the interest, and the full
/// repayment schedule.
class LoanScreen extends StatefulWidget {
  /// [form] is for tests; by default the screen owns its form.
  const LoanScreen({super.key, this.form});

  final LoanForm? form;

  @override
  State<LoanScreen> createState() => _LoanScreenState();
}

class _LoanScreenState extends State<LoanScreen> {
  late final LoanForm _form = widget.form ?? LoanForm();
  final Set<int> _expanded = {};

  @override
  void dispose() {
    if (widget.form == null) _form.dispose();
    super.dispose();
  }

  void _reset() {
    _expanded.clear();
    _form.reset();
  }

  void _toggle(int year) {
    setState(() {
      if (!_expanded.remove(year)) _expanded.add(year);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _form,
      builder: (context, _) {
        final result = _result();
        return CalculatorLayout(
          inputs: SectionCard(
            title: l10n.inputsTitle,
            trailing: TextButton(
              onPressed: _form.isDefault ? null : _reset,
              child: Text(l10n.actionReset),
            ),
            child: _Inputs(form: _form),
          ),
          results: SectionCard(
            child: result == null
                ? EmptyState(message: _hint(l10n))
                : _Results(result: result, months: _form.tenureMonths!),
          ),
          belowSlivers: result == null
              ? const []
              : repaymentScheduleSlivers(
                  context,
                  result: result,
                  view: _form.scheduleView,
                  onViewChanged: _form.setScheduleView,
                  startMonth: _form.startMonth,
                  startYear: _form.startYear,
                  expanded: _expanded,
                  onToggle: _toggle,
                ),
        );
      },
    );
  }

  /// The loan, or `null` while the inputs are incomplete or invalid.
  domain.EmiResult? _result() {
    final p = _form.principal;
    final r = _form.rate;
    final months = _form.tenureMonths;
    if (p == null || p <= 0 || r == null || r < 0 || r > 100) return null;
    if (months == null || months < 1 || months > domain.maxEmiMonths) {
      return null;
    }
    final outcome = domain.calculate(p, r, months);
    return outcome is domain.EmiResult ? outcome : null;
  }

  String _hint(AppLocalizations l10n) {
    final p = _form.principal;
    final r = _form.rate;
    if (p == null || p <= 0) return l10n.loanEmptyPrincipal;
    if (r == null || r < 0 || r > 100) return l10n.loanEmptyRate;
    final months = _form.tenureMonths;
    if (months != null && months >= 1 && months <= domain.maxEmiMonths) {
      return l10n.ruleTooLarge;
    }
    return l10n.loanEmptyTenure;
  }
}

class _Inputs extends StatelessWidget {
  const _Inputs({required this.form});

  final LoanForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final rev = form.revision;
    final principal = form.principal;
    final rate = form.rate;
    final years = form.unit == TenureUnit.years;
    final months = form.tenureMonths;

    String? tenureError;
    String? tenureHelper;
    if (form.tenure != null && months != null) {
      if (months < 1) {
        tenureError = l10n.loanTenureErrorMin;
      } else if (months > domain.maxEmiMonths) {
        tenureError = years
            ? l10n.loanTenureErrorMaxYears
            : l10n.loanTenureErrorMaxMonths;
      } else {
        tenureHelper = years
            ? l10n.loanTenureAsMonths(months)
            : l10n.loanTenureAsYears(f.plain(months / 12, maxDecimals: 2));
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppNumberField(
          key: ValueKey('principal-$rev'),
          label: l10n.loanPrincipalLabel,
          currency: true,
          initialValue: principal,
          errorText: principal != null && principal <= 0
              ? l10n.loanPrincipalError
              : null,
          onChanged: form.setPrincipal,
        ),
        const SizedBox(height: Gap.m),
        AppNumberField(
          key: ValueKey('rate-$rev'),
          label: l10n.loanRateLabel,
          suffix: l10n.loanRateSuffix,
          maxDecimals: 3,
          initialValue: rate,
          errorText: rate != null && rate > 100 ? l10n.loanRateError : null,
          onChanged: form.setRate,
        ),
        const SizedBox(height: Gap.m),
        AppNumberField(
          key: ValueKey('tenure-$rev'),
          label: l10n.loanTenureLabel,
          maxDecimals: years ? 1 : 0,
          initialValue: form.tenure,
          helperText: tenureHelper,
          errorText: tenureError,
          textInputAction: TextInputAction.done,
          onChanged: form.setTenure,
        ),
        const SizedBox(height: Gap.s),
        ChoiceSegment<TenureUnit>(
          selected: form.unit,
          onChanged: form.setUnit,
          options: [
            ChoiceOption(TenureUnit.years, l10n.loanUnitYears),
            ChoiceOption(TenureUnit.months, l10n.loanUnitMonths),
          ],
        ),
        const SizedBox(height: Gap.s),
        _MoreOptions(form: form),
      ],
    );
  }
}

/// The optional start month, collapsed by default.
class _MoreOptions extends StatelessWidget {
  const _MoreOptions({required this.form});

  final LoanForm form;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final now = DateTime.now();
    final startYear = form.startYear;
    final firstYear = (startYear != null && startYear < now.year - 1)
        ? startYear
        : now.year - 1;
    final lastYear = (startYear != null && startYear > now.year + 10)
        ? startYear
        : now.year + 10;

    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        tilePadding: EdgeInsets.zero,
        childrenPadding: EdgeInsets.zero,
        initiallyExpanded: form.hasStart,
        title: Text(l10n.loanMoreOptions),
        expandedCrossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.loanStartToggle),
            subtitle: Text(l10n.loanStartHelp),
            value: form.hasStart,
            onChanged: (on) =>
                on ? form.setStart(now.month, now.year) : form.clearStart(),
          ),
          if (form.hasStart) ...[
            const SizedBox(height: Gap.s),
            Row(
              children: [
                Expanded(
                  flex: 3,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey('start-month-${form.startMonth}'),
                    initialValue: form.startMonth,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.loanStartMonth),
                    items: [
                      for (var m = 1; m <= 12; m++)
                        DropdownMenuItem(
                          value: m,
                          child: Text(
                            monthName(f, m),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: (m) {
                      if (m != null) form.setStart(m, form.startYear!);
                    },
                  ),
                ),
                const SizedBox(width: Gap.m),
                Expanded(
                  flex: 2,
                  child: DropdownButtonFormField<int>(
                    key: ValueKey('start-year-${form.startYear}'),
                    initialValue: form.startYear,
                    isExpanded: true,
                    decoration: InputDecoration(labelText: l10n.loanStartYear),
                    items: [
                      for (var y = firstYear; y <= lastYear; y++)
                        DropdownMenuItem(value: y, child: Text(yearName(f, y))),
                    ],
                    onChanged: (y) {
                      if (y != null) form.setStart(form.startMonth!, y);
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: Gap.s),
          ],
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.result, required this.months});

  final domain.EmiResult result;
  final int months;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final f = context.numberFormat;
    final colors = context.appColors;
    final principalColor = colors.chartColor(0);
    final interestColor = colors.chartColor(2);

    final total = result.totalPayment;
    final interestShare = total <= 0 ? 0.0 : result.totalInterest / total * 100;
    final unit = 1 / _pow10(f.amountDecimals);
    final last = result.schedule.last.payment;
    final lastDiffers = (last - result.emi).abs() >= unit - 1e-9;
    final vsLoan = result.totalInterest / result.principal * 100;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultHero(
          label: l10n.loanHeroLabel,
          value: f.currencyAmount(result.emi),
          subLine: l10n.loanHeroSub(months),
        ),
        if (lastDiffers) ...[
          const SizedBox(height: Gap.s),
          Text(
            l10n.loanLastInstalment(f.currencyAmount(last)),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
        const Divider(height: Gap.xxl),
        Center(
          child: DonutChart(
            size: 200,
            values: [result.principal, result.totalInterest],
            colors: [principalColor, interestColor],
            semanticsLabel: l10n.loanChartSemantics(
              f.currencyAmount(result.principal),
              f.currencyAmount(result.totalInterest),
            ),
            center: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                f.currencyAmount(total),
                maxLines: 1,
                style: theme.textTheme.titleMedium,
              ),
            ),
          ),
        ),
        const SizedBox(height: Gap.l),
        _LegendRow(
          color: principalColor,
          name: l10n.loanLegendPrincipal,
          percent: f.percent(100 - interestShare),
          amount: f.currencyAmount(result.principal),
        ),
        _LegendRow(
          color: interestColor,
          name: l10n.loanLegendInterest,
          percent: f.percent(interestShare),
          amount: f.currencyAmount(result.totalInterest),
        ),
        const Divider(height: Gap.xxl),
        StatRow(
          // Wide amounts: two tiles to a row on a phone, not three.
          minTileWidth: 150,
          children: [
            StatTile(
              label: l10n.loanStatInterest,
              value: f.currencyAmount(result.totalInterest),
            ),
            StatTile(
              label: l10n.loanStatPayable,
              value: f.currencyAmount(total),
            ),
            StatTile(
              label: l10n.loanStatRatio,
              value: l10n.loanStatRatioValue(f.percent(vsLoan, decimals: 0)),
            ),
          ],
        ),
      ],
    );
  }

  static double _pow10(int n) {
    var v = 1.0;
    for (var i = 0; i < n; i++) {
      v *= 10;
    }
    return v;
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.color,
    required this.name,
    required this.percent,
    required this.amount,
  });

  final Color color;
  final String name;
  final String percent;
  final String amount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Gap.xs),
      child: Semantics(
        label: '$name: $percent, $amount',
        excludeSemantics: true,
        child: Row(
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: Gap.m),
            Expanded(
              flex: 5,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(name, style: theme.textTheme.bodyMedium),
                  Text(
                    percent,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Gap.s),
            Expanded(
              flex: 4,
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  amount,
                  maxLines: 1,
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
