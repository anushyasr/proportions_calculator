import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/profit_loss.dart' as domain;
import 'profit_loss_form.dart';

ToolSummary? summariseProfitLoss(
  ProfitLossForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final r = domain.calculateTrade(
    direction: form.direction,
    quantity: form.quantity,
    entryPrice: form.entryPrice,
    exitPrice: form.exitPrice,
    entryFee: form.entryFeeSpec,
    exitFee: form.exitFeeSpec,
    taxPercent: form.tax,
  );
  if (r is! domain.ProfitLoss) return null;
  final long = form.direction == domain.TradeDirection.long;
  final net = f.signedAmount(r.netPnl, withCurrency: true);
  final percent = f.signedPercent(r.returnPercent);
  final breakEven = r.breakEvenExitPrice;
  return ToolSummary(
    headline: l10n.summaryWithPercent(net, percent),
    detail: l10n.summaryTrade(
      f.plain(form.quantity!),
      shortMoney(f, form.entryPrice!),
      shortMoney(f, form.exitPrice!),
    ),
    shareText: shareTextOf(l10n, l10n.toolProfitLossTitle, [
      (
        l10n.summaryDirection,
        long ? l10n.plDirectionLong : l10n.plDirectionShort,
      ),
      (l10n.quantityLabel, f.plain(form.quantity!)),
      (
        long ? l10n.plBuyPriceLabel : l10n.plSellEntryLabel,
        f.currencyAmount(form.entryPrice!),
      ),
      (
        long ? l10n.plSellPriceLabel : l10n.plBuyBackLabel,
        f.currencyAmount(form.exitPrice!),
      ),
      (l10n.plStatFees, f.currencyAmount(r.totalFees)),
      if (r.tax > 0) (l10n.plStatTax, f.currencyAmount(r.tax)),
      (r.netPnl >= 0 ? l10n.plHeroProfit : l10n.plHeroLoss, net),
      (l10n.summaryReturn, percent),
      if (breakEven != null)
        (
          long ? l10n.plStatBreakEvenSell : l10n.plStatBreakEvenBuyBack,
          f.currencyAmount(breakEven),
        ),
    ]),
  );
}
