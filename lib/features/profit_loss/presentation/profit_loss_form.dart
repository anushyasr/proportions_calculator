import '../../../core/tools/tool_form.dart';

import '../domain/profit_loss.dart';

/// Every input of the Profit & loss tool, separate from the widget.
///
/// The prices and fees are in trade order: the *entry* is the buy when long
/// and the sell when short. Switching direction keeps them, so a typed entry
/// stays the entry.
class ProfitLossForm extends ToolForm {
  ProfitLossForm({
    this.direction = TradeDirection.long,
    this.quantity,
    this.entryPrice,
    this.exitPrice,
    this.entryFee,
    this.exitFee,
    this.entryFeeIsPercent = true,
    this.exitFeeIsPercent = true,
    this.tax,
  });

  /// Reads a saved form; anything missing or of the wrong type falls back to
  /// the default for that input.
  factory ProfitLossForm.fromJson(Object? json) {
    if (json is! Map) return ProfitLossForm();
    double? number(String key) {
      final v = json[key];
      return v is num && v.isFinite ? v.toDouble() : null;
    }

    bool flag(String key) => json[key] is bool ? json[key] as bool : true;

    return ProfitLossForm(
      direction:
          TradeDirection.values.asNameMap()[json['direction']] ??
          TradeDirection.long,
      quantity: number('quantity'),
      entryPrice: number('entryPrice'),
      exitPrice: number('exitPrice'),
      entryFee: number('entryFee'),
      exitFee: number('exitFee'),
      entryFeeIsPercent: flag('entryFeeIsPercent'),
      exitFeeIsPercent: flag('exitFeeIsPercent'),
      tax: number('tax'),
    );
  }

  TradeDirection direction;
  double? quantity;
  double? entryPrice;
  double? exitPrice;
  double? entryFee;
  double? exitFee;
  bool entryFeeIsPercent;
  bool exitFeeIsPercent;
  double? tax;
  int _revision = 0;

  /// Changes when values were set from code, so fields re-read them.
  int get revision => _revision;

  TradeFee get entryFeeSpec =>
      entryFeeIsPercent ? TradeFee.percent(entryFee) : TradeFee.fixed(entryFee);
  TradeFee get exitFeeSpec =>
      exitFeeIsPercent ? TradeFee.percent(exitFee) : TradeFee.fixed(exitFee);

  /// True when "More options" holds something.
  bool get hasMoreOptions => tax != null;

  @override
  bool get isDefault =>
      direction == TradeDirection.long &&
      quantity == null &&
      entryPrice == null &&
      exitPrice == null &&
      entryFee == null &&
      exitFee == null &&
      entryFeeIsPercent &&
      exitFeeIsPercent &&
      tax == null;

  void _set(void Function() change) {
    change();
    notifyListeners();
  }

  void setDirection(TradeDirection v) {
    if (v != direction) _set(() => direction = v);
  }

  void setQuantity(double? v) {
    if (v != quantity) _set(() => quantity = v);
  }

  void setEntryPrice(double? v) {
    if (v != entryPrice) _set(() => entryPrice = v);
  }

  void setExitPrice(double? v) {
    if (v != exitPrice) _set(() => exitPrice = v);
  }

  void setEntryFee(double? v) {
    if (v != entryFee) _set(() => entryFee = v);
  }

  void setExitFee(double? v) {
    if (v != exitFee) _set(() => exitFee = v);
  }

  void setEntryFeeIsPercent(bool v) {
    if (v != entryFeeIsPercent) _set(() => entryFeeIsPercent = v);
  }

  void setExitFeeIsPercent(bool v) {
    if (v != exitFeeIsPercent) _set(() => exitFeeIsPercent = v);
  }

  void setTax(double? v) {
    if (v != tax) _set(() => tax = v);
  }

  @override
  void reset() {
    direction = TradeDirection.long;
    quantity = null;
    entryPrice = null;
    exitPrice = null;
    entryFee = null;
    exitFee = null;
    entryFeeIsPercent = true;
    exitFeeIsPercent = true;
    tax = null;
    _revision++;
    notifyListeners();
  }

  @override
  Map<String, Object?> toJson() => {
    'direction': direction.name,
    'quantity': quantity,
    'entryPrice': entryPrice,
    'exitPrice': exitPrice,
    'entryFee': entryFee,
    'exitFee': exitFee,
    'entryFeeIsPercent': entryFeeIsPercent,
    'exitFeeIsPercent': exitFeeIsPercent,
    'tax': tax,
  };
}
