import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/result_hero.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../core/widgets/tenure_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/cagr.dart';
import 'cagr_form.dart';

/// CAGR: the yearly growth rate between a start and an end value.
class CagrScreen extends StatefulWidget {
  const CagrScreen({super.key, this.form});

  /// Given by the shell; without it the screen owns its form.
  final CagrForm? form;

  @override
  State<CagrScreen> createState() => _CagrScreenState();
}

class _CagrScreenState extends State<CagrScreen> {
  late final CagrForm _form = widget.form ?? CagrForm();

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
        final outcome = evaluateCagr(_form);
        return CalculatorLayout(
          jumpToResult: true,
          jumpValue: outcome is Cagr ? f.signedPercent(outcome.rate) : null,
          inputs: _inputs(l10n),
          results: switch (outcome) {
            Cagr() => _Results(
              result: outcome,
              period: tenureText(l10n, f, _form.period!, _form.unit),
            ),
            CagrFailure() => SectionCard(
              child: EmptyState(message: _hint(l10n, outcome.error)),
            ),
          },
        );
      },
    );
  }

  String _hint(AppLocalizations l10n, CagrError error) => switch (error) {
    CagrError.startMissing || CagrError.startNotPositive => l10n.cagrEmptyStart,
    CagrError.endMissing || CagrError.endNegative => l10n.cagrEmptyEnd,
    CagrError.periodMissing ||
    CagrError.periodOutOfRange => l10n.cagrEmptyPeriod,
    CagrError.tooLarge => l10n.errorTooLarge,
  };

  Widget _inputs(AppLocalizations l10n) {
    final rev = _form.revision;
    final start = _form.start;
    final end = _form.end;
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
            key: ValueKey('start-$rev'),
            label: l10n.cagrStartLabel,
            currency: true,
            maxDecimals: 4,
            initialValue: start,
            errorText: start != null && start <= 0
                ? l10n.errorGreaterThanZero
                : null,
            onChanged: _form.setStart,
          ),
          const SizedBox(height: Gap.m),
          AppNumberField(
            key: ValueKey('end-$rev'),
            label: l10n.cagrEndLabel,
            currency: true,
            maxDecimals: 4,
            initialValue: end,
            errorText: end != null && end < 0 ? l10n.errorNotNegative : null,
            onChanged: _form.setEnd,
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
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.result, required this.period});

  final Cagr result;
  final String period;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final rate = f.signedPercent(result.rate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultHero(
          label: l10n.toolCagrTitle,
          value: rate,
          valueIcon: result.rate > 0
              ? Icons.arrow_upward
              : result.rate < 0
              ? Icons.arrow_downward
              : Icons.remove,
          subLine: l10n.cagrHeroSub(period),
          semanticsLabel: l10n.cagrSemantics(rate, period),
        ),
        const SizedBox(height: Gap.m),
        StatRow(
          children: [
            StatTile(
              label: l10n.cagrStatTotal,
              value: f.signedPercent(result.totalGrowth),
            ),
            StatTile(
              label: l10n.cagrStatChange,
              value: f.signedAmount(result.change, withCurrency: true),
            ),
            StatTile(
              label: l10n.cagrStatMultiple,
              value: f.multiplier(result.multiple, decimals: 2),
            ),
          ],
        ),
      ],
    );
  }
}
