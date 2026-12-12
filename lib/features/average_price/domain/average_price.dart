/// Why an average price could not be computed.
enum AveragePriceError {
  // Average of buys.
  noBuys,
  quantityMissing,
  quantityNotPositive,
  priceMissing,
  priceNotPositive,
  feesNegative,

  // Reach a target average.
  heldQuantityMissing,
  heldQuantityNotPositive,
  averageMissing,
  averageNotPositive,
  newPriceMissing,
  newPriceNotPositive,
  targetMissing,
  targetNotPositive,

  /// The new price equals the current average, so buying cannot change it.
  samePrice,

  /// Averaging down (new price below the average): the target must lie
  /// strictly between the new price and the average.
  targetOutsideDown,

  /// Averaging up (new price above the average): same, the other way.
  targetOutsideUp,
  notFinite,
}

/// Outcome of an average-price calculation.
sealed class AveragePriceOutcome {
  const AveragePriceOutcome();
}

/// One buy. A `null` field is an empty input.
class BuyLot {
  const BuyLot({this.quantity, this.price});
  final double? quantity;
  final double? price;

  /// Both fields empty: the row is ignored.
  bool get isEmpty => quantity == null && price == null;
}

/// A problem with one buy row.
final class AveragePriceFailure extends AveragePriceOutcome {
  const AveragePriceFailure(this.error, {this.row});

  final AveragePriceError error;

  /// The 0-based row at fault (buys mode), or `null`.
  final int? row;
}

/// The average of several buys.
final class AverageOfBuys extends AveragePriceOutcome {
  const AverageOfBuys({
    required this.averagePrice,
    required this.totalQuantity,
    required this.totalCost,
    required this.fees,
    required this.lowestPrice,
    required this.highestPrice,
    required this.buyCount,
  });

  /// Total cost (fees included) ÷ total quantity.
  final double averagePrice;
  final double totalQuantity;

  /// Cost of the buys plus [fees].
  final double totalCost;
  final double fees;
  final double lowestPrice;
  final double highestPrice;

  /// Rows that counted (empty rows excluded).
  final int buyCount;
}

/// How much to buy at a new price to reach a target average.
final class TargetAverage extends AveragePriceOutcome {
  const TargetAverage({
    required this.quantity,
    required this.cost,
    required this.wholeQuantity,
    required this.wholeCost,
    required this.wholeAverage,
    required this.newTotalQuantity,
    required this.newTotalCost,
    required this.averagingDown,
  });

  /// Exact units to buy.
  final double quantity;
  final double cost;

  /// [quantity] rounded **up**, so the target is reached.
  final double wholeQuantity;
  final double wholeCost;

  /// The average after buying [wholeQuantity].
  final double wholeAverage;

  /// After buying the exact [quantity].
  final double newTotalQuantity;
  final double newTotalCost;
  final bool averagingDown;
}

/// Error for one row, or `null` when it is fine (or empty).
AveragePriceError? checkBuyRow(BuyLot lot) {
  if (lot.isEmpty) return null;
  final q = lot.quantity;
  final p = lot.price;
  if (q == null) return AveragePriceError.quantityMissing;
  if (p == null) return AveragePriceError.priceMissing;
  if (!q.isFinite || !p.isFinite) return AveragePriceError.notFinite;
  if (q <= 0) return AveragePriceError.quantityNotPositive;
  if (p <= 0) return AveragePriceError.priceNotPositive;
  return null;
}

/// The average price of [lots] plus optional total [fees].
///
/// Completely empty rows are ignored. A row with one value, or a value that
/// is not above 0, fails with that row's index.
AveragePriceOutcome averageOfBuys(List<BuyLot> lots, {double? fees}) {
  var qty = 0.0;
  var cost = 0.0;
  var low = double.infinity;
  var high = 0.0;
  var count = 0;
  for (var i = 0; i < lots.length; i++) {
    final lot = lots[i];
    final bad = checkBuyRow(lot);
    if (bad != null) return AveragePriceFailure(bad, row: i);
    if (lot.isEmpty) continue;
    count++;
    qty += lot.quantity!;
    cost += lot.quantity! * lot.price!;
    if (lot.price! < low) low = lot.price!;
    if (lot.price! > high) high = lot.price!;
  }
  if (count == 0) return const AveragePriceFailure(AveragePriceError.noBuys);
  final f = fees ?? 0;
  if (!f.isFinite) {
    return const AveragePriceFailure(AveragePriceError.notFinite);
  }
  if (f < 0) return const AveragePriceFailure(AveragePriceError.feesNegative);
  final total = cost + f;
  final avg = total / qty;
  if (!avg.isFinite || !total.isFinite) {
    return const AveragePriceFailure(AveragePriceError.notFinite);
  }
  return AverageOfBuys(
    averagePrice: avg,
    totalQuantity: qty,
    totalCost: total,
    fees: f,
    lowestPrice: low,
    highestPrice: high,
    buyCount: count,
  );
}

/// Units to buy at [newPrice] so that, with the [heldQuantity] bought at
/// [heldAverage], the average becomes [target].
///
/// q = Q₀·(P₀ − T) / (T − P₁); valid only when T lies strictly between P₁
/// and P₀.
AveragePriceOutcome reachTargetAverage({
  required double? heldQuantity,
  required double? heldAverage,
  required double? newPrice,
  required double? target,
}) {
  AveragePriceOutcome fail(AveragePriceError e) => AveragePriceFailure(e);
  if (heldQuantity == null) return fail(AveragePriceError.heldQuantityMissing);
  if (heldAverage == null) return fail(AveragePriceError.averageMissing);
  if (newPrice == null) return fail(AveragePriceError.newPriceMissing);
  if (target == null) return fail(AveragePriceError.targetMissing);
  if (![heldQuantity, heldAverage, newPrice, target].every((v) => v.isFinite)) {
    return fail(AveragePriceError.notFinite);
  }
  if (heldQuantity <= 0) return fail(AveragePriceError.heldQuantityNotPositive);
  if (heldAverage <= 0) return fail(AveragePriceError.averageNotPositive);
  if (newPrice <= 0) return fail(AveragePriceError.newPriceNotPositive);
  if (target <= 0) return fail(AveragePriceError.targetNotPositive);
  if (newPrice == heldAverage) return fail(AveragePriceError.samePrice);

  final down = newPrice < heldAverage;
  final between = down
      ? target > newPrice && target < heldAverage
      : target < newPrice && target > heldAverage;
  if (!between) {
    return fail(
      down
          ? AveragePriceError.targetOutsideDown
          : AveragePriceError.targetOutsideUp,
    );
  }

  final q = heldQuantity * (heldAverage - target) / (target - newPrice);
  if (!q.isFinite) return fail(AveragePriceError.notFinite);
  // Ignore float noise (100.00000000000001 is 100, not 101 units).
  final whole = (q - 1e-9).ceilToDouble();
  final heldCost = heldQuantity * heldAverage;
  return TargetAverage(
    quantity: q,
    cost: q * newPrice,
    wholeQuantity: whole,
    wholeCost: whole * newPrice,
    wholeAverage: (heldCost + whole * newPrice) / (heldQuantity + whole),
    newTotalQuantity: heldQuantity + q,
    newTotalCost: heldCost + q * newPrice,
    averagingDown: down,
  );
}
