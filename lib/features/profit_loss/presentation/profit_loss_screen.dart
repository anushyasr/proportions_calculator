import 'package:material_ui/material_ui.dart';

import '../../../core/settings/settings_scope.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/app_number_field.dart';
import '../../../core/widgets/calculator_layout.dart';
import '../../../core/widgets/change_badge.dart';
import '../../../core/widgets/choice_segment.dart';
import '../../../core/widgets/empty_state.dart';
import '../../../core/widgets/inline_message.dart';
import '../../../core/widgets/more_options.dart';
import '../../../core/widgets/result_hero.dart';
import '../../../core/widgets/section_card.dart';
import '../../../core/widgets/stat_tile.dart';
import '../../../core/widgets/unit_number_field.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profit_loss.dart' as domain;
import 'profit_loss_form.dart';

/// Profit & loss: the net result of a trade after fees and tax, the return
/// and the break-even price.
class ProfitLossScreen extends StatefulWidget {
  const ProfitLossScreen({super.key, this.form});

  /// [form] is for tests; by default the screen owns its form.
  final ProfitLossForm? form;

  @override
  State<ProfitLossScreen> createState() => _ProfitLossScreenState();
}

class _ProfitLossScreenState extends State<ProfitLossScreen> {
  late final ProfitLossForm _form = widget.form ?? ProfitLossForm();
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
        final outcome = domain.calculateTrade(
          direction: _form.direction,
          quantity: _form.quantity,
          entryPrice: _form.entryPrice,
          exitPrice: _form.exitPrice,
          entryFee: _form.entryFeeSpec,
          exitFee: _form.exitFeeSpec,
          taxPercent: _form.tax,
        );
        final error = outcome is domain.ProfitLossFailure
            ? outcome.error
            : null;
        final f = context.numberFormat;
        return CalculatorLayout(
          jumpToResult: true,
          jumpValue: outcome is domain.ProfitLoss
              ? f.signedAmount(outcome.netPnl, withCurrency: true)
              : null,
          mode: ChoiceSegment<domain.TradeDirection>(
            selected: _form.direction,
            onChanged: _form.setDirection,
            options: [
              ChoiceOption(domain.TradeDirection.long, l10n.plDirectionLong),
              ChoiceOption(domain.TradeDirection.short, l10n.plDirectionShort),
            ],
          ),
          inputs: _inputs(l10n, error),
          results: outcome is domain.ProfitLoss
              ? _Results(result: outcome)
              : SectionCard(child: EmptyState(message: _hint(l10n, error))),
        );
      },
    );
  }

  String _hint(AppLocalizations l10n, domain.ProfitLossError? error) {
    final long = _form.direction == domain.TradeDirection.long;
    return switch (error) {
      domain.ProfitLossError.entryMissing ||
      domain.ProfitLossError.entryNotPositive =>
        long ? l10n.plEmptyBuy : l10n.plEmptySell,
      domain.ProfitLossError.exitMissing ||
      domain.ProfitLossError.exitNegative =>
        long ? l10n.plEmptySell : l10n.plEmptyBuyBack,
      domain.ProfitLossError.notFinite => l10n.errorTooLarge,
      _ => l10n.plEmptyQuantity,
    };
  }

  Widget _inputs(AppLocalizations l10n, domain.ProfitLossError? error) {
    final long = _form.direction == domain.TradeDirection.long;
    final rev = _form.revision;
    final q = _form.quantity;
    final entry = _form.entryPrice;
    final taxError = _form.tax != null && (_form.tax! < 0 || _form.tax! > 100)
        ? l10n.plTaxError
        : null;
    final entryFee = UnitNumberField(
      key: ValueKey('entry-fee-$rev'),
      label: long ? l10n.plBuyFeeLabel : l10n.plSellFeeLabel,
      initialValue: _form.entryFee,
      isPercent: _form.entryFeeIsPercent,
      onChanged: _form.setEntryFee,
      onUnitChanged: _form.setEntryFeeIsPercent,
    );
    final exitFee = UnitNumberField(
      key: ValueKey('exit-fee-$rev'),
      label: long ? l10n.plSellFeeLabel : l10n.plBuyFeeLabel,
      initialValue: _form.exitFee,
      isPercent: _form.exitFeeIsPercent,
      onChanged: _form.setExitFee,
      onUnitChanged: _form.setExitFeeIsPercent,
      textInputAction: _moreOpen ? TextInputAction.next : TextInputAction.done,
    );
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
            key: ValueKey('quantity-$rev'),
            label: l10n.quantityLabel,
            maxDecimals: 4,
            initialValue: _form.quantity,
            errorText: q != null && q <= 0 ? l10n.errorGreaterThanZero : null,
            onChanged: _form.setQuantity,
          ),
          const SizedBox(height: Gap.m),
          AppNumberField(
            key: ValueKey('entry-$rev'),
            label: long ? l10n.plBuyPriceLabel : l10n.plSellEntryLabel,
            currency: true,
            maxDecimals: 4,
            initialValue: _form.entryPrice,
            errorText: entry != null && entry <= 0
                ? l10n.errorGreaterThanZero
                : null,
            onChanged: _form.setEntryPrice,
          ),
          const SizedBox(height: Gap.m),
          AppNumberField(
            key: ValueKey('exit-$rev'),
            label: long ? l10n.plSellPriceLabel : l10n.plBuyBackLabel,
            currency: true,
            maxDecimals: 4,
            initialValue: _form.exitPrice,
            onChanged: _form.setExitPrice,
          ),
          const SizedBox(height: Gap.m),
          entryFee,
          const SizedBox(height: Gap.m),
          exitFee,
          const SizedBox(height: Gap.s),
          MoreOptions(
            initiallyExpanded: _moreOpen,
            onExpansionChanged: (open) => setState(() => _moreOpen = open),
            children: [
              AppNumberField(
                key: ValueKey('tax-$rev'),
                label: l10n.plTaxLabel,
                suffix: '%',
                helperText: l10n.plTaxHelper,
                initialValue: _form.tax,
                textInputAction: TextInputAction.done,
                errorText: taxError,
                onChanged: _form.setTax,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Results extends StatelessWidget {
  const _Results({required this.result});

  final domain.ProfitLoss result;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final f = context.numberFormat;
    final net = result.netPnl;
    final long = result.direction == domain.TradeDirection.long;
    // Only when there is tax to pay: a loss pays none, whatever the setting.
    final showTax = result.tax > 0;
    final profit = net >= 0;
    final fees = f.currencyAmount(result.totalFees);
    final absPercent = f.plain(result.returnPercent.abs(), maxDecimals: 2);
    final value = f.signedAmount(net, withCurrency: true);
    // Shows as zero at the chosen decimals: no sign, no arrow.
    final flat = double.parse(net.abs().toStringAsFixed(f.amountDecimals)) == 0;
    final icon = flat
        ? Icons.remove
        : net > 0
        ? Icons.arrow_upward
        : Icons.arrow_downward;
    final breakEven = result.breakEvenExitPrice;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ResultHero(
          label: profit ? l10n.plHeroProfit : l10n.plHeroLoss,
          value: value,
          valueIcon: icon,
          semanticsLabel: flat
              ? l10n.plSemanticsFlat
              : profit
              ? l10n.plSemanticsProfit(f.currencyAmount(net.abs()), absPercent)
              : l10n.plSemanticsLoss(f.currencyAmount(net.abs()), absPercent),
          badge: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ChangeBadge(
              value: flat ? 0 : net,
              text: f.signedPercent(result.returnPercent),
            ),
          ),
          subLine: showTax
              ? l10n.plHeroSubTax(fees, f.currencyAmount(result.tax))
              : l10n.plHeroSub(fees),
        ),
        const SizedBox(height: Gap.m),
        StatRow(
          minTileWidth: 140,
          children: [
            StatTile(
              label: l10n.plStatGross,
              value: f.signedAmount(result.grossPnl, withCurrency: true),
            ),
            StatTile(label: l10n.plStatFees, value: fees),
            if (showTax)
              StatTile(
                label: l10n.plStatTax,
                value: f.currencyAmount(result.tax),
              ),
            StatTile(
              label: long
                  ? l10n.plStatBreakEvenSell
                  : l10n.plStatBreakEvenBuyBack,
              value: breakEven == null ? '–' : f.currencyAmount(breakEven),
            ),
            StatTile(
              label: l10n.plStatEntryValue,
              value: f.currencyAmount(result.entryValue),
            ),
            StatTile(
              label: l10n.plStatExitValue,
              value: f.currencyAmount(result.exitValue),
            ),
          ],
        ),
        if (breakEven == null) ...[
          const SizedBox(height: Gap.m),
          InlineMessage(text: l10n.plNoBreakEven),
        ],
      ],
    );
  }
}
