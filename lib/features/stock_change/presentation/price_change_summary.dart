import '../../../core/format/app_number_format.dart';
import '../../../core/tools/tool_summary.dart';
import '../../../l10n/app_localizations.dart';
import '../domain/stock_change.dart' as domain;
import 'price_change_form.dart';

ToolSummary? summarisePriceChange(
  PriceChangeForm form,
  AppLocalizations l10n,
  AppNumberFormat f,
) {
  final compare = form.mode == PriceChangeMode.compare;
  final r = compare
      ? domain.compare(form.start, form.end)
      : domain.fromTargetPercent(form.start, form.percent);
  if (r is! domain.StockChange) return null;
  final title = l10n.toolPriceChangeTitle;
  final pct = f.signedPercent(r.percentChange);
  return ToolSummary(
    headline: compare ? pct : f.currencyAmount(r.current),
    detail: compare
        ? l10n.summaryArrow(shortMoney(f, r.initial), shortMoney(f, r.current))
        : l10n.summaryPair(shortMoney(f, r.initial), pct),
    shareText: shareTextOf(l10n, title, [
      (l10n.priceChangeStartLabel, f.currencyAmount(r.initial)),
      if (compare) ...[
        (l10n.priceChangeEndLabel, f.currencyAmount(r.current)),
        (l10n.priceChangeHeroChange, pct),
        (
          l10n.priceChangeStatChange,
          f.signedAmount(r.absoluteChange, withCurrency: true),
        ),
      ] else ...[
        (l10n.priceChangePercentLabel, pct),
        (l10n.priceChangeHeroNewPrice, f.currencyAmount(r.current)),
      ],
    ]),
  );
}
