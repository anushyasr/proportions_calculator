/// Which way the trade goes.
enum TradeDirection {
  /// Buy first, sell later.
  long,

  /// Sell first, buy back later.
  short,
}

/// Why a trade could not be computed.
enum ProfitLossError {
  quantityMissing,
  quantityNotPositive,
  entryMissing,
  entryNotPositive,
  exitMissing,
  exitNegative,
  entryFeeNegative,
  exitFeeNegative,
  taxOutOfRange,
  notFinite,
}

/// A fee on one side of the trade: a % of that side's trade value, or a
/// fixed amount. An empty value is 0.
class TradeFee {
  const TradeFee.percent([double? value]) : _value = value, isPercent = true;
  const TradeFee.fixed([double? value]) : _value = value, isPercent = false;

  final double? _value;
  final bool isPercent;

  double get value => _value ?? 0;

  /// The % as a fraction (0.001 for 0.1%), or 0 for a fixed fee.
  double get rate => isPercent ? value / 100 : 0;

  /// The fixed amount, or 0 for a % fee.
  double get fixed => isPercent ? 0 : value;

  double on(double tradeValue) => tradeValue * rate + fixed;
}

/// Outcome of a profit & loss calculation.
sealed class ProfitLossOutcome {
  const ProfitLossOutcome();
}

final class ProfitLossFailure extends ProfitLossOutcome {
  const ProfitLossFailure(this.error);
  final ProfitLossError error;
}

/// A valid result. "Entry" is the first trade (the buy when long, the sell
/// when short), "exit" the closing one.
final class ProfitLoss extends ProfitLossOutcome {
  const ProfitLoss({
    required this.direction,
    required this.grossPnl,
    required this.entryFee,
    required this.exitFee,
    required this.tax,
    required this.netPnl,
    required this.returnPercent,
    required this.entryValue,
    required this.exitValue,
    required this.breakEvenExitPrice,
  });

  final TradeDirection direction;

  /// Q·S − Q·B, before fees and tax.
  final double grossPnl;
  final double entryFee;
  final double exitFee;
  double get totalFees => entryFee + exitFee;

  /// Only on a positive result before tax.
  final double tax;
  final double netPnl;

  /// Net ÷ entry cost (long: Q·B + buy fee; short: Q·S).
  final double returnPercent;

  /// Q × the entry / exit price.
  final double entryValue;
  final double exitValue;

  /// The exit price at which net is 0 (before tax), or `null` when none
  /// exists (fees of 100% or more, or a negative price).
  final double? breakEvenExitPrice;
}

/// Net result of one trade.
///
/// [entryPrice] / [exitPrice] are in trade order: long = buy then sell,
/// short = sell then buy back. [entryFee] / [exitFee] belong to the same
/// first / second trade.
ProfitLossOutcome calculateTrade({
  required TradeDirection direction,
  required double? quantity,
  required double? entryPrice,
  required double? exitPrice,
  TradeFee entryFee = const TradeFee.percent(),
  TradeFee exitFee = const TradeFee.percent(),
  double? taxPercent,
}) {
  ProfitLossOutcome fail(ProfitLossError e) => ProfitLossFailure(e);
  if (quantity == null) return fail(ProfitLossError.quantityMissing);
  if (entryPrice == null) return fail(ProfitLossError.entryMissing);
  if (exitPrice == null) return fail(ProfitLossError.exitMissing);
  final tax = taxPercent ?? 0;
  if (![quantity, entryPrice, exitPrice, tax].every((v) => v.isFinite) ||
      !entryFee.value.isFinite ||
      !exitFee.value.isFinite) {
    return fail(ProfitLossError.notFinite);
  }
  if (quantity <= 0) return fail(ProfitLossError.quantityNotPositive);
  if (entryPrice <= 0) return fail(ProfitLossError.entryNotPositive);
  if (exitPrice < 0) return fail(ProfitLossError.exitNegative);
  if (entryFee.value < 0) return fail(ProfitLossError.entryFeeNegative);
  if (exitFee.value < 0) return fail(ProfitLossError.exitFeeNegative);
  if (tax < 0 || tax > 100) return fail(ProfitLossError.taxOutOfRange);

  final long = direction == TradeDirection.long;
  final entryValue = quantity * entryPrice;
  final exitValue = quantity * exitPrice;
  final entryFeeAmount = entryFee.on(entryValue);
  final exitFeeAmount = exitFee.on(exitValue);
  // Long: Q·S − Q·B. Short: Q·S (entry) − Q·B (exit).
  final gross = long ? exitValue - entryValue : entryValue - exitValue;
  final beforeTax = gross - entryFeeAmount - exitFeeAmount;
  final taxAmount = beforeTax > 0 ? beforeTax * tax / 100 : 0.0;
  final net = beforeTax - taxAmount;
  final entryCost = long ? entryValue + entryFeeAmount : entryValue;

  double? breakEven;
  if (long) {
    // Sell side fee f_s, F_s; buy side is already paid.
    final divisor = quantity * (1 - exitFee.rate);
    if (divisor > 0) {
      breakEven = (entryValue + entryFeeAmount + exitFee.fixed) / divisor;
    }
  } else {
    // Entry is the sell (f_s, F_s); exit is the buy back (f_b, F_b).
    final sellProceeds = entryValue * (1 - entryFee.rate) - entryFee.fixed;
    final divisor = quantity * (1 + exitFee.rate);
    final b = (sellProceeds - exitFee.fixed) / divisor;
    if (b > 0) breakEven = b;
  }
  if (breakEven != null && !breakEven.isFinite) breakEven = null;

  final ret = net / entryCost * 100;
  if (!net.isFinite || !ret.isFinite) return fail(ProfitLossError.notFinite);
  return ProfitLoss(
    direction: direction,
    grossPnl: gross,
    entryFee: entryFeeAmount,
    exitFee: exitFeeAmount,
    tax: taxAmount,
    netPnl: net,
    returnPercent: ret,
    entryValue: entryValue,
    exitValue: exitValue,
    breakEvenExitPrice: breakEven,
  );
}
