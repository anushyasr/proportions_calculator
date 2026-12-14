import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/average_price.dart' as domain;
import 'average_price_form.dart';

ToolSummary? summariseAveragePrice(
  AveragePriceForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final buys = form.mode == AveragePriceMode.buys;
  final outcome = buys
      ? domain.averageOfBuys([
          for (final b in form.buys)
            domain.BuyLot(quantity: b.quantity, price: b.price),
        ], fees: form.fees)
      : domain.reachTargetAverage(
          heldQuantity: form.heldQuantity,
          heldAverage: form.heldAverage,
          newPrice: form.newPrice,
          target: form.target,
        );
  final title = l10n.toolAveragePriceTitle;
  String units(double v) => l10n.unitsCount(v, f.plain(v));
  switch (outcome) {
    case domain.AverageOfBuys():
      final price = f.currencyAmount(outcome.averagePrice);
      final cost = f.currencyAmount(outcome.totalCost);
      return ToolSummary(
        headline: l10n.summaryAverage(price),
        detail: l10n.averageHeroSub(
          units(outcome.totalQuantity),
          shortMoney(f, outcome.totalCost),
        ),
        shareText: shareTextOf(l10n, title, [
          for (var i = 0; i < form.buys.length; i++)
            if (form.buys[i].quantity != null && form.buys[i].price != null)
              (
                l10n.averageBuyTitle(i + 1),
                l10n.summaryTimes(
                  f.plain(form.buys[i].quantity!),
                  f.currencyAmount(form.buys[i].price!),
                ),
              ),
          if ((form.fees ?? 0) != 0)
            (l10n.averageFeesLabel, f.currencyAmount(form.fees!)),
          (l10n.averageStatQuantity, f.plain(outcome.totalQuantity)),
          (l10n.averageStatCost, cost),
          (l10n.averageHeroLabel, price),
        ]),
      );
    case domain.TargetAverage():
      return ToolSummary(
        headline: l10n.averageTargetHeroValue(
          outcome.quantity,
          f.plain(outcome.quantity),
        ),
        detail: l10n.summaryTarget(
          shortMoney(f, form.target!),
          shortMoney(f, form.newPrice!),
        ),
        shareText: shareTextOf(l10n, title, [
          (l10n.averageHeldQuantityLabel, f.plain(form.heldQuantity!)),
          (l10n.averageHeldAverageLabel, f.currencyAmount(form.heldAverage!)),
          (l10n.averageNewPriceLabel, f.currencyAmount(form.newPrice!)),
          (l10n.averageTargetLabel, f.currencyAmount(form.target!)),
          (l10n.averageWholeBuy, units(outcome.quantity)),
          (l10n.averageWholeCost, f.currencyAmount(outcome.cost)),
        ]),
      );
    case domain.AveragePriceFailure():
      return null;
  }
}
