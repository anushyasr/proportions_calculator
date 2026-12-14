import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/choice_segment.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/growth_results.dart';
import '../../../core/widgets/more_options.dart';
import '../../../core/widgets/result_hero.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../core/widgets/tenure_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/recurring_investment.dart';
import 'recurring_investment_form.dart';

/// Recurring investment (SIP): what a monthly amount could grow to.
class RecurringInvestmentScreen extends StatefulWidget {
  const RecurringInvestmentScreen({super.key, this.form});

  /// Given by the shell; without it the screen owns its form.
  final RecurringInvestmentForm? form;

  @override
  State<RecurringInvestmentScreen> createState() =>
      _RecurringInvestmentScreenState();
}

class _RecurringInvestmentScreenState extends State<RecurringInvestmentScreen> {
  late final RecurringInvestmentForm _form =
      widget.form ?? RecurringInvestmentForm();
  late bool _moreOpen = _form.hasMoreOptions;

  @override
  void dispose() {
    if (widget.form == null) _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    return ListenableBuilder(
      listenable: _form,
      builder: (context, _) {
        final outcome = evaluateRecurring(_form);
        return CalculatorLayout(
          jumpToResult: true,
          jumpValue: outcome is RecurringInvestment
              ? f.currencyAmount(outcome.futureValue)
              : null,
          inputs: _inputs(l10n),
          results: switch (outcome) {
            RecurringInvestment() => _Results(
              result: outcome,
              period: tenureText(l10n, f, _form.period!, _form.unit),
              showFinal: (_form.stepUp ?? 0) > 0,
            ),
            RecurringFailure() => SectionCard(
              child: EmptyState(message: _hint(l10n, outcome.error)),
            ),
          },
        );
      },
    );
  }

  String _hint(AppLocalizations l10n, RecurringError error) => switch (error) {
    RecurringError.monthlyMissing ||
    RecurringError.monthlyNotPositive => l10n.sipEmptyMonthly,
    RecurringError.rateMissing ||
    RecurringError.rateOutOfRange => l10n.sipEmptyRate,
    RecurringError.periodMissing ||
    RecurringError.periodOutOfRange => l10n.sipEmptyPeriod,
    RecurringError.stepUpOutOfRange ||
    RecurringError.lumpSumNegative => l10n.sipEmptyOptions,
    RecurringError.tooLarge => l10n.errorTooLarge,
  };

  Widget _inputs(AppLocalizations l10n) {
    final rev = _form.revision;
    final monthly = _form.monthly;
    final rate = _form.annualReturn;
    final stepUp = _form.stepUp;
    final lumpSum = _form.lumpSum;
    return SectionCard(
      title: l10n.inputsTitle,
      trailing: TextButton(
        onPressed: _form.isDefault ? null : _form.reset,
        child: Text(l10n.actionReset),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppNumberField(
            key: ValueKey('monthly-$rev'),
            label: l10n.sipMonthlyLabel,
            currency: true,
            maxDecimals: 4,
            initialValue: monthly,
            errorText: monthly != null && monthly <= 0
                ? l10n.errorGreaterThanZero
                : null,
            onChanged: _form.setMonthly,
          ),
          const SizedBox(height: Gap.m),
          AppNumberField(
            key: ValueKey('return-$rev'),
            label: l10n.sipRateLabel,
            suffix: '%',
            maxDecimals: 4,
            initialValue: rate,
            errorText: rate != null && rate > 100 ? l10n.errorRateRange : null,
            onChanged: _form.setAnnualReturn,
          ),
          const SizedBox(height: Gap.m),
          TenureField.period(
            l10n,
            key: ValueKey('period-$rev'),
            value: _form.period,
            unit: _form.unit,
            textInputAction: _moreOpen
                ? TextInputAction.next
                : TextInputAction.done,
            onChanged: _form.setPeriod,
            onUnitChanged: _form.setUnit,
          ),
          const SizedBox(height: Gap.s),
          MoreOptions(
            initiallyExpanded: _moreOpen,
            onExpansionChanged: (open) => setState(() => _moreOpen = open),
            children: [
              AppNumberField(
                key: ValueKey('step-$rev'),
                label: l10n.sipStepUpLabel,
                suffix: '%',
                maxDecimals: 4,
                helperText: l10n.sipStepUpHelper,
                initialValue: stepUp,
                errorText: stepUp != null && stepUp > 100
                    ? l10n.errorRateRange
                    : null,
                onChanged: _form.setStepUp,
              ),
              AppNumberField(
                key: ValueKey('lump-$rev'),
                label: l10n.sipLumpLabel,
                currency: true,
                maxDecimals: 4,
                initialValue: lumpSum,
                textInputAction: TextInputAction.done,
                onChanged: _form.setLumpSum,
              ),
              ChoiceSegment<PaymentTiming>(
                selected: _form.timing,
                onChanged: _form.setTiming,
                options: [
                  ChoiceOption(PaymentTiming.start, l10n.sipTimingStart),
                  ChoiceOption(PaymentTiming.end, l10n.sipTimingEnd),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({
    required this.result,
    required this.period,
    required this.showFinal,
  });

  final RecurringInvestment result;
  final String period;
  final bool showFinal;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final f = context.numberFormat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultHero(
          label: l10n.sipHeroLabel,
          value: f.currencyAmount(result.futureValue),
          subLine: l10n.sipHeroSub(period),
          trailing: growthDonut(
            context,
            invested: result.invested,
            value: result.futureValue,
          ),
        ),
        const SizedBox(height: Gap.s),
        Text(
          l10n.sipNote,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: Gap.m),
        StatRow(
          minTileWidth: 150,
          children: [
            StatTile(
              label: l10n.sipStatInvested,
              value: f.currencyAmount(result.invested),
            ),
            StatTile(
              label: l10n.sipStatGains,
              value: f.currencyAmount(
                f.shownDifference(result.futureValue, result.invested),
              ),
            ),
            if (showFinal)
              StatTile(
                label: l10n.sipStatFinal,
                value: f.currencyAmount(result.finalMonthly),
              ),
          ],
        ),
        const SizedBox(height: Gap.m),
        GrowthChart(points: result.years),
      ],
    );
  }
}
