import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inline_message.dart';
import '../../../core/widgets/more_options.dart';
import '../../../core/widgets/result_hero.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../core/widgets/unit_number_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/position_size.dart' as domain;
import 'position_size_form.dart';

/// Position size: how many units to buy so a stop-out loses a set amount.
class PositionSizeScreen extends StatefulWidget {
  const PositionSizeScreen({super.key, this.form});

  /// [form] is for tests; by default the screen owns its form.
  final PositionSizeForm? form;

  @override
  State<PositionSizeScreen> createState() => _PositionSizeScreenState();
}

class _PositionSizeScreenState extends State<PositionSizeScreen> {
  late final PositionSizeForm _form = widget.form ?? PositionSizeForm();
  late bool _moreOpen = _form.hasMoreOptions;

  @override
  void dispose() {
    if (widget.form == null) _form.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: _form,
      builder: (context, _) {
        final outcome = domain.calculatePositionSize(
          account: _form.account,
          riskValue: _form.risk,
          riskIsPercent: _form.riskIsPercent,
          entry: _form.entry,
          stop: _form.stop,
          target: _form.target,
          fractional: _form.fractional,
        );
        return CalculatorLayout(
          inputs: _inputs(l10n, outcome),
          results: switch (outcome) {
            domain.PositionSize() => _Results(result: outcome),
            domain.PositionSizeFailure() => SectionCard(
              child: EmptyState(message: _hint(l10n, outcome.error)),
            ),
          },
        );
      },
    );
  }

  String _hint(AppLocalizations l10n, domain.PositionSizeError error) =>
      switch (error) {
        domain.PositionSizeError.accountMissing ||
        domain.PositionSizeError.accountNotPositive => l10n.psEmptyAccount,
        domain.PositionSizeError.riskMissing ||
        domain.PositionSizeError.riskNotPositive ||
        domain.PositionSizeError.riskPercentOver100 => l10n.psEmptyRisk,
        domain.PositionSizeError.entryMissing ||
        domain.PositionSizeError.entryNotPositive => l10n.psEmptyEntry,
        domain.PositionSizeError.notFinite => l10n.errorTooLarge,
        _ => l10n.psEmptyStop,
      };

  Widget _inputs(AppLocalizations l10n, domain.PositionSizeOutcome outcome) {
    final rev = _form.revision;
    final error = outcome is domain.PositionSizeFailure ? outcome.error : null;
    final result = outcome is domain.PositionSize ? outcome : null;
    final entry = _form.entry;
    final stop = _form.stop;
    final target = _form.target;
    String? positive(double? v) =>
        v != null && v <= 0 ? l10n.errorGreaterThanZero : null;

    // Direction follows from where the stop is.
    final direction =
        result?.direction ??
        (entry != null && stop != null && stop != entry
            ? (stop < entry
                  ? domain.PositionDirection.long
                  : domain.PositionDirection.short)
            : null);
    final directionHelper = direction == null
        ? null
        : l10n.psDirectionHelper(
            direction == domain.PositionDirection.long
                ? l10n.psDirectionLong
                : l10n.psDirectionShort,
          );
    final targetError = result?.targetIssue == null
        ? positive(target)
        : result!.direction == domain.PositionDirection.long
        ? l10n.psTargetWrongLong
        : l10n.psTargetWrongShort;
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
            key: ValueKey('account-$rev'),
            label: l10n.psAccountLabel,
            currency: true,
            initialValue: _form.account,
            errorText: positive(_form.account),
            onChanged: _form.setAccount,
          ),
          const SizedBox(height: Gap.m),
          UnitNumberField(
            key: ValueKey('risk-$rev'),
            label: l10n.psRiskLabel,
            initialValue: _form.risk,
            isPercent: _form.riskIsPercent,
            percentLabel: l10n.psRiskPercentName,
            amountLabel: l10n.psRiskAmountName,
            onChanged: _form.setRisk,
            onUnitChanged: _form.setRiskIsPercent,
            errorText: error == domain.PositionSizeError.riskPercentOver100
                ? l10n.psRiskPercentError
                : positive(_form.risk),
          ),
          const SizedBox(height: Gap.m),
          AppNumberField(
            key: ValueKey('entry-$rev'),
            label: l10n.psEntryLabel,
            currency: true,
            maxDecimals: 4,
            initialValue: _form.entry,
            errorText: positive(entry),
            onChanged: _form.setEntry,
          ),
          const SizedBox(height: Gap.m),
          AppNumberField(
            key: ValueKey('stop-$rev'),
            label: l10n.psStopLabel,
            currency: true,
            maxDecimals: 4,
            initialValue: _form.stop,
            helperText: directionHelper,
            errorText: error == domain.PositionSizeError.stopEqualsEntry
                ? l10n.psStopEqualsEntry
                : positive(stop),
            onChanged: _form.setStop,
          ),
          const SizedBox(height: Gap.m),
          AppNumberField(
            key: ValueKey('target-$rev'),
            label: l10n.psTargetLabel,
            currency: true,
            maxDecimals: 4,
            initialValue: _form.target,
            errorText: targetError,
            textInputAction: _moreOpen
                ? TextInputAction.next
                : TextInputAction.done,
            onChanged: _form.setTarget,
          ),
          const SizedBox(height: Gap.s),
          MoreOptions(
            initiallyExpanded: _moreOpen,
            onExpansionChanged: (open) => setState(() => _moreOpen = open),
            children: [
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.psFractionalLabel),
                subtitle: Text(l10n.psFractionalHelper),
                value: _form.fractional,
                onChanged: _form.setFractional,
              ),
            ],
          ),
          const SizedBox(height: Gap.xs),
          Text(
            l10n.psNote,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.result});

  final domain.PositionSize result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final units = l10n.unitsCount(result.units, f.plain(result.units));
    final value = f.currencyAmount(result.positionValue);
    final risk = f.currencyAmount(result.actualRisk);
    final ratio = result.riskReward;
    final profit = result.potentialProfit;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultHero(
          label: l10n.psHeroLabel,
          value: units,
          copyText: f.plain(result.units),
          subLine: l10n.psHeroSub(value, risk),
          semanticsLabel: l10n.psSemantics(units, value, risk),
        ),
        if (result.isZero) ...[
          const SizedBox(height: Gap.m),
          InlineMessage(text: l10n.psZeroUnits),
        ],
        const SizedBox(height: Gap.m),
        StatRow(
          minTileWidth: 140,
          children: [
            StatTile(label: l10n.psStatValue, value: value),
            StatTile(
              label: l10n.psStatPercent,
              value: f.percent(result.percentOfAccount),
            ),
            StatTile(label: l10n.psStatRisk, value: risk),
            if (ratio != null)
              StatTile(
                label: l10n.psStatRewardRisk,
                value: l10n.psRewardRiskValue(f.amount(ratio, decimals: 2)),
              ),
            if (profit != null)
              StatTile(
                label: l10n.psStatProfit,
                value: f.currencyAmount(profit),
              ),
          ],
        ),
        if (result.needsLeverage) ...[
          const SizedBox(height: Gap.m),
          InlineMessage(kind: MessageKind.warning, text: l10n.psWarnLeverage),
        ],
      ],
    );
  }
}
