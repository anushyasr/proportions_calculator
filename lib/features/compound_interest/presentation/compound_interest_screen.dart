import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/growth_results.dart';
import '../../../core/widgets/result_hero.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../core/widgets/tenure_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/compound_interest.dart';
import 'compound_interest_form.dart';
import 'compound_interest_summary.dart';

/// Compound interest: what a one-off amount grows to.
class CompoundInterestScreen extends StatefulWidget {
  const CompoundInterestScreen({super.key, this.form});

  /// Given by the shell; without it the screen owns its form.
  final CompoundInterestForm? form;

  @override
  State<CompoundInterestScreen> createState() => _CompoundInterestScreenState();
}

class _CompoundInterestScreenState extends State<CompoundInterestScreen> {
  late final CompoundInterestForm _form = widget.form ?? CompoundInterestForm();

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
        final outcome = evaluateCompound(_form);
        return CalculatorLayout(
          jumpToResult: true,
          jumpValue: outcome is CompoundInterest
              ? f.currencyAmount(outcome.futureValue)
              : null,
          inputs: _inputs(l10n),
          results: switch (outcome) {
            CompoundInterest() => _Results(
              result: outcome,
              subLine: l10n.compoundHeroSub(
                tenureText(l10n, f, _form.period!, _form.unit),
                f.plain(_form.rate!),
                compoundingAdverb(l10n, _form.compounding),
              ),
            ),
            CompoundFailure() => SectionCard(
              child: EmptyState(message: _hint(l10n, outcome.error)),
            ),
          },
        );
      },
    );
  }

  String _hint(AppLocalizations l10n, CompoundError error) => switch (error) {
    CompoundError.amountMissing ||
    CompoundError.amountNotPositive => l10n.compoundEmptyAmount,
    CompoundError.rateMissing ||
    CompoundError.rateOutOfRange => l10n.compoundEmptyRate,
    CompoundError.periodMissing ||
    CompoundError.periodOutOfRange => l10n.compoundEmptyPeriod,
    CompoundError.tooLarge => l10n.errorTooLarge,
  };

  Widget _inputs(AppLocalizations l10n) {
    final rev = _form.revision;
    final amount = _form.amount;
    final rate = _form.rate;
    final theme = Theme.of(context);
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
            key: ValueKey('amount-$rev'),
            label: l10n.compoundAmountLabel,
            currency: true,
            maxDecimals: 4,
            initialValue: amount,
            errorText: amount != null && amount <= 0
                ? l10n.errorGreaterThanZero
                : null,
            onChanged: _form.setAmount,
          ),
          const SizedBox(height: Gap.m),
          AppNumberField(
            key: ValueKey('rate-$rev'),
            label: l10n.compoundRateLabel,
            suffix: '%',
            maxDecimals: 4,
            initialValue: rate,
            errorText: rate != null && rate > 100 ? l10n.errorRateRange : null,
            onChanged: _form.setRate,
          ),
          const SizedBox(height: Gap.m),
          TenureField.period(
            l10n,
            key: ValueKey('period-$rev'),
            value: _form.period,
            unit: _form.unit,
            onChanged: _form.setPeriod,
            onUnitChanged: _form.setUnit,
          ),
          const SizedBox(height: Gap.m),
          DropdownButtonFormField<Compounding>(
            key: ValueKey('compounding-$rev'),
            initialValue: _form.compounding,
            isExpanded: true,
            style: theme.textTheme.titleMedium,
            decoration: InputDecoration(
              labelText: l10n.compoundFrequencyLabel,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: Gap.l,
                vertical: Gap.m,
              ),
            ),
            items: [
              for (final c in Compounding.values)
                DropdownMenuItem(
                  value: c,
                  child: Text(
                    compoundingName(l10n, c),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: (c) {
              if (c != null) _form.setCompounding(c);
            },
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.result, required this.subLine});

  final CompoundInterest result;
  final String subLine;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultHero(
          label: l10n.compoundHeroLabel,
          value: f.currencyAmount(result.futureValue),
          subLine: subLine,
          trailing: growthDonut(
            context,
            invested: result.amount,
            value: result.futureValue,
          ),
        ),
        const SizedBox(height: Gap.m),
        StatRow(
          minTileWidth: 150,
          children: [
            StatTile(
              label: l10n.compoundStatInterest,
              value: f.currencyAmount(
                f.shownDifference(result.futureValue, result.amount),
              ),
            ),
            StatTile(
              label: l10n.compoundStatEffective,
              value: f.percent(result.effectiveRate),
            ),
          ],
        ),
        const SizedBox(height: Gap.m),
        GrowthChart(
          points: [
            for (final v in result.yearValues)
              (invested: result.amount, value: v),
          ],
        ),
      ],
    );
  }
}
