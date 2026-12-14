import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/choice_segment.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/more_options.dart';
import '../../../core/widgets/result_hero.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/average_price.dart' as domain;
import 'average_price_form.dart';

/// Average price: the average cost of several buys, or how much to buy to
/// reach a target average.
class AveragePriceScreen extends StatefulWidget {
  const AveragePriceScreen({super.key, this.form});

  /// [form] is for tests; by default the screen owns its form.
  final AveragePriceForm? form;

  @override
  State<AveragePriceScreen> createState() => _AveragePriceScreenState();
}

class _AveragePriceScreenState extends State<AveragePriceScreen> {
  late final AveragePriceForm _form = widget.form ?? AveragePriceForm();
  late bool _moreOpen = _form.fees != null;

  @override
  void dispose() {
    if (widget.form == null) _form.dispose();
    super.dispose();
  }

  List<domain.BuyLot> get _lots => [
    for (final b in _form.buys)
      domain.BuyLot(quantity: b.quantity, price: b.price),
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    return ListenableBuilder(
      listenable: _form,
      builder: (context, _) {
        final buys = _form.mode == AveragePriceMode.buys;
        final outcome = buys
            ? domain.averageOfBuys(_lots, fees: _form.fees)
            : domain.reachTargetAverage(
                heldQuantity: _form.heldQuantity,
                heldAverage: _form.heldAverage,
                newPrice: _form.newPrice,
                target: _form.target,
              );
        final String? jumpValue = switch (outcome) {
          domain.AverageOfBuys() => f.currencyAmount(outcome.averagePrice),
          domain.TargetAverage() => l10n.averageTargetHeroValue(
            outcome.quantity,
            f.plain(outcome.quantity),
          ),
          _ => null,
        };
        return CalculatorLayout(
          jumpToResult: true,
          jumpValue: jumpValue,
          mode: ChoiceSegment<AveragePriceMode>(
            selected: _form.mode,
            onChanged: _form.setMode,
            options: [
              ChoiceOption(AveragePriceMode.buys, l10n.averageModeBuys),
              ChoiceOption(AveragePriceMode.target, l10n.averageModeTarget),
            ],
          ),
          inputs: SectionCard(
            title: l10n.inputsTitle,
            trailing: TextButton(
              onPressed: _form.isDefault ? null : _form.reset,
              child: Text(l10n.actionReset),
            ),
            child: buys ? _buysInputs(l10n) : _targetInputs(l10n, outcome),
          ),
          results: switch (outcome) {
            domain.AverageOfBuys() => _BuysResults(result: outcome),
            domain.TargetAverage() => _TargetResults(result: outcome),
            domain.AveragePriceFailure() => SectionCard(
              child: EmptyState(message: _hint(l10n, outcome.error)),
            ),
          },
        );
      },
    );
  }

  String _hint(
    AppLocalizations l10n,
    domain.AveragePriceError error,
  ) => switch (error) {
    domain.AveragePriceError.heldQuantityMissing ||
    domain.AveragePriceError.heldQuantityNotPositive => l10n.averageEmptyHeld,
    domain.AveragePriceError.averageMissing ||
    domain.AveragePriceError.averageNotPositive => l10n.averageEmptyAverage,
    domain.AveragePriceError.newPriceMissing ||
    domain.AveragePriceError.newPriceNotPositive => l10n.averageEmptyNewPrice,
    domain.AveragePriceError.targetMissing ||
    domain.AveragePriceError.targetNotPositive ||
    domain.AveragePriceError.targetOutsideDown ||
    domain.AveragePriceError.targetOutsideUp ||
    domain.AveragePriceError.samePrice => l10n.averageEmptyTarget,
    domain.AveragePriceError.notFinite => l10n.errorTooLarge,
    _ => l10n.averageEmptyBuys,
  };

  // ----------------------------------------------------------- buys mode

  Widget _buysInputs(AppLocalizations l10n) {
    final rev = _form.revision;
    final buys = _form.buys;
    final n = buys.length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < n; i++) ...[
          _BuyRow(
            key: ValueKey('buy-$rev-${buys[i].id}'),
            index: i,
            entry: buys[i],
            canRemove: _form.canRemove,
            lastIsDone: i == n - 1 && !_moreOpen,
            onQuantity: (v) => _form.setQuantity(i, v),
            onPrice: (v) => _form.setPrice(i, v),
            onRemove: () => _form.removeBuy(i),
          ),
          if (i < n - 1) const Divider(height: Gap.xxl),
        ],
        const SizedBox(height: Gap.m),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: OutlinedButton.icon(
            onPressed: _form.canAdd ? _form.addBuy : null,
            icon: const Icon(Icons.add),
            label: Text(l10n.averageAddBuy),
          ),
        ),
        const SizedBox(height: Gap.s),
        MoreOptions(
          initiallyExpanded: _moreOpen,
          onExpansionChanged: (open) => setState(() => _moreOpen = open),
          children: [
            AppNumberField(
              key: ValueKey('fees-$rev'),
              label: l10n.averageFeesLabel,
              currency: true,
              maxDecimals: 4,
              helperText: l10n.averageFeesHelper,
              initialValue: _form.fees,
              textInputAction: TextInputAction.done,
              onChanged: _form.setFees,
            ),
          ],
        ),
      ],
    );
  }

  // --------------------------------------------------------- target mode

  Widget _targetInputs(AppLocalizations l10n, domain.AveragePriceOutcome o) {
    final f = context.numberFormat;
    final rev = _form.revision;
    final p0 = _form.heldAverage;
    final p1 = _form.newPrice;
    final error = o is domain.AveragePriceFailure ? o.error : null;
    final targetError = switch (error) {
      domain.AveragePriceError.samePrice => l10n.averageErrSamePrice,
      domain.AveragePriceError.targetOutsideDown
          when p0 != null && p1 != null =>
        l10n.averageErrTargetDown(f.currencyAmount(p1), f.currencyAmount(p0)),
      domain.AveragePriceError.targetOutsideUp when p0 != null && p1 != null =>
        l10n.averageErrTargetUp(f.currencyAmount(p0), f.currencyAmount(p1)),
      domain.AveragePriceError.targetNotPositive => l10n.errorGreaterThanZero,
      _ => null,
    };
    String? positive(double? v) =>
        v != null && v <= 0 ? l10n.errorGreaterThanZero : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppNumberField(
          key: ValueKey('held-$rev'),
          label: l10n.averageHeldQuantityLabel,
          maxDecimals: 4,
          initialValue: _form.heldQuantity,
          errorText: positive(_form.heldQuantity),
          onChanged: _form.setHeldQuantity,
        ),
        const SizedBox(height: Gap.m),
        AppNumberField(
          key: ValueKey('avg-$rev'),
          label: l10n.averageHeldAverageLabel,
          currency: true,
          maxDecimals: 4,
          initialValue: _form.heldAverage,
          errorText: positive(_form.heldAverage),
          onChanged: _form.setHeldAverage,
        ),
        const SizedBox(height: Gap.m),
        AppNumberField(
          key: ValueKey('new-$rev'),
          label: l10n.averageNewPriceLabel,
          currency: true,
          maxDecimals: 4,
          initialValue: _form.newPrice,
          errorText: positive(_form.newPrice),
          onChanged: _form.setNewPrice,
        ),
        const SizedBox(height: Gap.m),
        AppNumberField(
          key: ValueKey('target-$rev'),
          label: l10n.averageTargetLabel,
          currency: true,
          maxDecimals: 4,
          initialValue: _form.target,
          textInputAction: TextInputAction.done,
          errorText: targetError,
          onChanged: _form.setTarget,
        ),
      ],
    );
  }
}

/// One buy: its title and remove button, then quantity and price.
class _BuyRow extends StatelessWidget {
  const _BuyRow({
    required super.key,
    required this.index,
    required this.entry,
    required this.canRemove,
    required this.lastIsDone,
    required this.onQuantity,
    required this.onPrice,
    required this.onRemove,
  });

  final int index;
  final BuyEntry entry;
  final bool canRemove;
  final bool lastIsDone;
  final ValueChanged<double?> onQuantity;
  final ValueChanged<double?> onPrice;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final title = l10n.averageBuyTitle(index + 1);
    final problem = domain.checkBuyRow(
      domain.BuyLot(quantity: entry.quantity, price: entry.price),
    );
    final quantityError = switch (problem) {
      domain.AveragePriceError.quantityMissing => l10n.errorQuantityRequired,
      domain.AveragePriceError.quantityNotPositive => l10n.errorGreaterThanZero,
      _ => null,
    };
    final priceError = switch (problem) {
      domain.AveragePriceError.priceMissing => l10n.errorPriceRequired,
      domain.AveragePriceError.priceNotPositive => l10n.errorGreaterThanZero,
      _ => null,
    };
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: title,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ConstrainedBox(
            constraints: const BoxConstraints(minHeight: minTouchTarget),
            child: Row(
              children: [
                Expanded(
                  child: ExcludeSemantics(
                    child: Text(title, style: theme.textTheme.titleSmall),
                  ),
                ),
                if (canRemove)
                  IconButton(
                    tooltip: l10n.averageRemoveBuy(index + 1),
                    icon: const Icon(Icons.remove_circle_outline),
                    onPressed: onRemove,
                  ),
              ],
            ),
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppNumberField(
                  label: l10n.quantityLabel,
                  maxDecimals: 4,
                  initialValue: entry.quantity,
                  errorText: quantityError,
                  onChanged: onQuantity,
                ),
              ),
              const SizedBox(width: Gap.m),
              Expanded(
                child: AppNumberField(
                  label: l10n.averagePriceLabel,
                  currency: true,
                  maxDecimals: 4,
                  initialValue: entry.price,
                  errorText: priceError,
                  textInputAction: lastIsDone
                      ? TextInputAction.done
                      : TextInputAction.next,
                  onChanged: onPrice,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BuysResults extends StatelessWidget {
  const _BuysResults({required this.result});

  final domain.AverageOfBuys result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final price = f.currencyAmount(result.averagePrice);
    final quantity = l10n.unitsCount(
      result.totalQuantity,
      f.plain(result.totalQuantity),
    );
    final cost = f.currencyAmount(result.totalCost);
    final same = result.lowestPrice == result.highestPrice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultHero(
          label: l10n.averageHeroLabel,
          value: price,
          subLine: l10n.averageHeroSub(quantity, cost),
          semanticsLabel: l10n.averageSemantics(price, quantity, cost),
        ),
        const SizedBox(height: Gap.m),
        StatRow(
          minTileWidth: 140,
          children: [
            StatTile(
              label: l10n.averageStatQuantity,
              value: f.plain(result.totalQuantity),
            ),
            StatTile(label: l10n.averageStatCost, value: cost),
          ],
        ),
        const SizedBox(height: Gap.m),
        StatTile(
          label: l10n.averageStatRange,
          value: same
              ? f.currencyAmount(result.lowestPrice)
              : l10n.averageRangeValue(
                  f.currencyAmount(result.lowestPrice),
                  f.currencyAmount(result.highestPrice),
                ),
        ),
      ],
    );
  }
}

class _TargetResults extends StatelessWidget {
  const _TargetResults({required this.result});

  final domain.TargetAverage result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final theme = Theme.of(context);
    final value = l10n.averageTargetHeroValue(
      result.quantity,
      f.plain(result.quantity),
    );
    final cost = f.currencyAmount(result.cost);
    final whole = result.wholeQuantity;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultHero(
          label: l10n.averageTargetHeroLabel,
          value: value,
          copyText: f.plain(result.quantity),
          subLine: l10n.averageTargetHeroSub(cost),
          semanticsLabel: l10n.averageTargetSemantics(
            value,
            l10n.averageTargetHeroSub(cost),
          ),
        ),
        const SizedBox(height: Gap.m),
        SectionCard(
          title: l10n.averageWholeTitle,
          child: Column(
            children: [
              _Line(
                label: l10n.averageWholeBuy,
                value: l10n.unitsCount(whole, f.plain(whole)),
                style: theme.textTheme.titleMedium,
              ),
              _Line(
                label: l10n.averageWholeCost,
                value: f.currencyAmount(result.wholeCost),
              ),
              _Line(
                label: l10n.averageWholeAverage,
                value: f.currencyAmount(result.wholeAverage),
              ),
            ],
          ),
        ),
        const SizedBox(height: Gap.m),
        StatRow(
          minTileWidth: 140,
          children: [
            StatTile(
              label: l10n.averageStatNewQuantity,
              value: f.plain(result.newTotalQuantity),
            ),
            StatTile(
              label: l10n.averageStatNewCost,
              value: f.currencyAmount(result.newTotalCost),
            ),
          ],
        ),
      ],
    );
  }
}

/// A label on the left and its value on the right.
class _Line extends StatelessWidget {
  const _Line({required this.label, required this.value, this.style});

  final String label;
  final String value;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      label: '$label: $value',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: Gap.xs),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(width: Gap.m),
            Flexible(
              child: Text(
                value,
                textAlign: TextAlign.end,
                style: style ?? theme.textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
