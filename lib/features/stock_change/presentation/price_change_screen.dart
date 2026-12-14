import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/change_badge.dart';
import '../../../core/widgets/choice_segment.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/result_hero.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/stock_change.dart' as domain;
import 'price_change_form.dart';

/// Price change: the % between two prices, or the price after a % move.
class PriceChangeScreen extends StatefulWidget {
  const PriceChangeScreen({super.key, this.form});

  /// Given by the shell; without it the screen owns its form.
  final PriceChangeForm? form;

  @override
  State<PriceChangeScreen> createState() => _PriceChangeScreenState();
}

class _PriceChangeScreenState extends State<PriceChangeScreen> {
  late final PriceChangeForm _form = widget.form ?? PriceChangeForm();

  static const List<double> _chips = [-10, -5, 5, 10, 25];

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
        final compare = _form.mode == PriceChangeMode.compare;
        final outcome = compare
            ? domain.compare(_form.start, _form.end)
            : domain.fromTargetPercent(_form.start, _form.percent);
        return CalculatorLayout(
          mode: ChoiceSegment<PriceChangeMode>(
            selected: _form.mode,
            onChanged: _form.setMode,
            options: [
              ChoiceOption(
                PriceChangeMode.compare,
                l10n.priceChangeModeCompare,
              ),
              ChoiceOption(
                PriceChangeMode.percent,
                l10n.priceChangeModePercent,
              ),
            ],
          ),
          inputs: _inputs(context, l10n, compare),
          results: outcome is domain.StockChange
              ? _Results(result: outcome, compare: compare)
              : SectionCard(
                  child: EmptyState(message: _hint(l10n, outcome, compare)),
                ),
        );
      },
    );
  }

  String _hint(
    AppLocalizations l10n,
    domain.StockChangeOutcome outcome,
    bool compare,
  ) {
    final error = outcome is domain.StockChangeFailure ? outcome.error : null;
    return switch (error) {
      domain.StockChangeError.initialMissing ||
      domain.StockChangeError.initialNotPositive => l10n.priceChangeEmptyStart,
      domain.StockChangeError.currentMissing ||
      domain.StockChangeError.currentNegative => l10n.priceChangeEmptyEnd,
      domain.StockChangeError.percentMissing ||
      domain.StockChangeError.percentBelowMinus100 =>
        l10n.priceChangeEmptyPercent,
      _ => l10n.priceChangeEmptyHuge,
    };
  }

  Widget _inputs(BuildContext context, AppLocalizations l10n, bool compare) {
    final f = context.numberFormat;
    final colors = context.appColors;
    final rev = _form.revision;
    final start = _form.start;
    final end = _form.end;
    final percent = _form.percent;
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
            label: l10n.priceChangeStartLabel,
            currency: true,
            initialValue: _form.start,
            errorText: start != null && start <= 0
                ? l10n.priceChangeStartError
                : null,
            onChanged: _form.setStart,
          ),
          const SizedBox(height: Gap.m),
          if (compare)
            AppNumberField(
              key: ValueKey('end-$rev'),
              label: l10n.priceChangeEndLabel,
              currency: true,
              initialValue: _form.end,
              textInputAction: TextInputAction.done,
              errorText: end != null && end < 0
                  ? l10n.priceChangeEndError
                  : null,
              onChanged: _form.setEnd,
            )
          else ...[
            AppNumberField(
              key: ValueKey('percent-$rev'),
              label: l10n.priceChangePercentLabel,
              suffix: '%',
              allowNegative: true,
              initialValue: _form.percent,
              textInputAction: TextInputAction.done,
              errorText: percent != null && percent < -100
                  ? l10n.priceChangePercentError
                  : null,
              onChanged: _form.setPercent,
            ),
            const SizedBox(height: Gap.m),
            Wrap(
              spacing: Gap.xs,
              runSpacing: Gap.s,
              children: [
                for (final p in _chips)
                  ActionChip(
                    // Tight on purpose: all five fit one line at 412 dp. The
                    // arrow is part of the label, so no avatar spacing.
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    labelPadding: const EdgeInsets.symmetric(horizontal: 4),
                    labelStyle: Theme.of(context).textTheme.labelMedium,
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          p > 0 ? Icons.arrow_upward : Icons.arrow_downward,
                          size: 12,
                          color: p > 0 ? colors.gain : colors.loss,
                        ),
                        const SizedBox(width: 2),
                        Text(f.signedPercent(p, decimals: 0)),
                      ],
                    ),
                    onPressed: () => _form.applyPercent(p),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.result, required this.compare});

  final domain.StockChange result;
  final bool compare;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final pct = result.percentChange;
    final icon = pct > 0
        ? Icons.arrow_upward
        : pct < 0
        ? Icons.arrow_downward
        : Icons.remove;
    final absPercent = f.plain(pct.abs(), maxDecimals: 2);
    final recovery = domain.recoveryPercent(result.initial, result.current);

    final hero = compare
        ? ResultHero(
            label: l10n.priceChangeHeroChange,
            value: f.signedPercent(pct),
            valueIcon: icon,
            semanticsLabel: pct > 0
                ? l10n.priceChangeSemanticsUp(absPercent)
                : pct < 0
                ? l10n.priceChangeSemanticsDown(absPercent)
                : l10n.priceChangeSemanticsFlat,
            subLine: l10n.priceChangeFromTo(
              f.currencyAmount(result.initial),
              f.currencyAmount(result.current),
            ),
          )
        : ResultHero(
            label: l10n.priceChangeHeroNewPrice,
            value: f.currencyAmount(result.current),
            semanticsLabel: l10n.priceChangeSemanticsNewPrice(
              f.currencyAmount(result.current),
              pct > 0
                  ? l10n.priceChangeDirectionUp(absPercent)
                  : pct < 0
                  ? l10n.priceChangeDirectionDown(absPercent)
                  : l10n.priceChangeDirectionFlat,
            ),
            badge: Align(
              alignment: AlignmentDirectional.centerStart,
              child: ChangeBadge(value: pct, text: f.signedPercent(pct)),
            ),
          );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        hero,
        const SizedBox(height: Gap.m),
        StatRow(
          children: [
            StatTile(
              label: l10n.priceChangeStatChange,
              value: f.signedAmount(result.absoluteChange, withCurrency: true),
            ),
            StatTile(
              label: l10n.priceChangeStatMultiplier,
              value: f.multiplier(result.multiplier),
            ),
            StatTile(
              label: l10n.priceChangeStatRecovery,
              value: recovery == null ? '–' : f.signedPercent(recovery),
            ),
          ],
        ),
      ],
    );
  }
}
