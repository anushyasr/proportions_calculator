import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/average_price/domain/average_price.dart';

void main() {
  group('averageOfBuys', () {
    AverageOfBuys ok(AveragePriceOutcome o) {
      expect(o, isA<AverageOfBuys>());
      return o as AverageOfBuys;
    }

    AveragePriceFailure bad(AveragePriceOutcome o) {
      expect(o, isA<AveragePriceFailure>());
      return o as AveragePriceFailure;
    }

    test('100 @ 50 and 50 @ 40 averages 46.67 over 150 units, cost 7,000', () {
      final r = ok(
        averageOfBuys(const [
          BuyLot(quantity: 100, price: 50),
          BuyLot(quantity: 50, price: 40),
        ]),
      );
      expect(r.averagePrice, closeTo(46.6667, 1e-4));
      expect(r.averagePrice.toStringAsFixed(2), '46.67');
      expect(r.totalQuantity, 150);
      expect(r.totalCost, 7000);
      expect(r.lowestPrice, 40);
      expect(r.highestPrice, 50);
      expect(r.buyCount, 2);
    });

    test('one row is its own price', () {
      final r = ok(averageOfBuys(const [BuyLot(quantity: 3, price: 12.5)]));
      expect(r.averagePrice, 12.5);
      expect(r.lowestPrice, r.highestPrice);
    });

    test('fees are part of the cost and the average', () {
      final r = ok(
        averageOfBuys(const [
          BuyLot(quantity: 100, price: 50),
          BuyLot(quantity: 50, price: 40),
        ], fees: 30),
      );
      expect(r.totalCost, 7030);
      expect(r.fees, 30);
      expect(r.averagePrice, closeTo(7030 / 150, 1e-9));
    });

    test('completely empty rows are ignored', () {
      final r = ok(
        averageOfBuys(const [
          BuyLot(),
          BuyLot(quantity: 10, price: 5),
          BuyLot(),
        ]),
      );
      expect(r.buyCount, 1);
      expect(r.averagePrice, 5);
    });

    test('no filled rows is noBuys', () {
      expect(
        bad(averageOfBuys(const [BuyLot(), BuyLot()])).error,
        AveragePriceError.noBuys,
      );
    });

    test('a half-filled row fails with its index', () {
      final a = bad(
        averageOfBuys(const [
          BuyLot(quantity: 10, price: 5),
          BuyLot(quantity: 4),
        ]),
      );
      expect(a.error, AveragePriceError.priceMissing);
      expect(a.row, 1);
      final b = bad(
        averageOfBuys(const [BuyLot(price: 4), BuyLot(quantity: 1, price: 1)]),
      );
      expect(b.error, AveragePriceError.quantityMissing);
      expect(b.row, 0);
    });

    test('zero quantity or price fails', () {
      expect(
        bad(averageOfBuys(const [BuyLot(quantity: 0, price: 5)])).error,
        AveragePriceError.quantityNotPositive,
      );
      expect(
        bad(averageOfBuys(const [BuyLot(quantity: 1, price: 0)])).error,
        AveragePriceError.priceNotPositive,
      );
    });

    test('negative fees fail', () {
      expect(
        bad(averageOfBuys(const [BuyLot(quantity: 1, price: 1)], fees: -1))
            .error,
        AveragePriceError.feesNegative,
      );
    });

    test('20 rows add up', () {
      final lots = [
        for (var i = 1; i <= 20; i++) BuyLot(quantity: i.toDouble(), price: 10),
      ];
      final r = ok(averageOfBuys(lots));
      expect(r.totalQuantity, 210);
      expect(r.totalCost, 2100);
      expect(r.averagePrice, 10);
      expect(r.buyCount, 20);
    });

    test('overflow is notFinite', () {
      expect(
        bad(averageOfBuys(const [BuyLot(quantity: 1e308, price: 1e308)])).error,
        AveragePriceError.notFinite,
      );
    });
  });

  group('reachTargetAverage', () {
    TargetAverage ok(AveragePriceOutcome o) {
      expect(o, isA<TargetAverage>());
      return o as TargetAverage;
    }

    AveragePriceError err(AveragePriceOutcome o) {
      expect(o, isA<AveragePriceFailure>());
      return (o as AveragePriceFailure).error;
    }

    AveragePriceOutcome run({
      double? q = 100,
      double? p0 = 50,
      double? p1 = 40,
      double? t = 45,
    }) => reachTargetAverage(
      heldQuantity: q,
      heldAverage: p0,
      newPrice: p1,
      target: t,
    );

    test('100 @ 50, buy at 40, target 45 → buy 100 for 4,000, average 45', () {
      final r = ok(run());
      expect(r.quantity, closeTo(100, 1e-9));
      expect(r.cost, closeTo(4000, 1e-6));
      expect(r.wholeQuantity, 100); // no float noise rounding up to 101
      expect(r.wholeCost, 4000);
      expect(r.wholeAverage, closeTo(45, 1e-9));
      expect(r.newTotalQuantity, closeTo(200, 1e-9));
      expect(r.newTotalCost, closeTo(9000, 1e-6));
      expect(r.averagingDown, isTrue);
    });

    test('target 46 → 66.6667, whole 67, average 45.99', () {
      final r = ok(run(t: 46));
      expect(r.quantity, closeTo(66.6667, 1e-4));
      expect(r.wholeQuantity, 67);
      expect(r.wholeCost, 2680);
      expect(r.wholeAverage.toStringAsFixed(2), '45.99');
      // Rounding up reaches the target: the average is at or below it.
      expect(r.wholeAverage, lessThanOrEqualTo(46));
    });

    test('averaging up: 100 @ 50, buy at 60, target 55 → buy 100', () {
      final r = ok(run(p1: 60, t: 55));
      expect(r.quantity, closeTo(100, 1e-9));
      expect(r.wholeAverage, closeTo(55, 1e-9));
      expect(r.averagingDown, isFalse);
    });

    test('averaging up rounds up to reach the target', () {
      final r = ok(run(p1: 60, t: 54));
      expect(r.quantity, closeTo(66.6667, 1e-4));
      expect(r.wholeQuantity, 67);
      expect(r.wholeAverage, greaterThanOrEqualTo(54));
    });

    test('target outside the range', () {
      expect(err(run(t: 50)), AveragePriceError.targetOutsideDown);
      expect(err(run(t: 40)), AveragePriceError.targetOutsideDown);
      expect(err(run(t: 55)), AveragePriceError.targetOutsideDown);
      expect(err(run(t: 35)), AveragePriceError.targetOutsideDown);
      expect(err(run(p1: 60, t: 50)), AveragePriceError.targetOutsideUp);
      expect(err(run(p1: 60, t: 45)), AveragePriceError.targetOutsideUp);
      expect(err(run(p1: 60, t: 65)), AveragePriceError.targetOutsideUp);
    });

    test('new price equal to the average cannot change it', () {
      expect(err(run(p1: 50, t: 45)), AveragePriceError.samePrice);
    });

    test('missing and non-positive inputs', () {
      expect(err(run(q: null)), AveragePriceError.heldQuantityMissing);
      expect(err(run(p0: null)), AveragePriceError.averageMissing);
      expect(err(run(p1: null)), AveragePriceError.newPriceMissing);
      expect(err(run(t: null)), AveragePriceError.targetMissing);
      expect(err(run(q: 0)), AveragePriceError.heldQuantityNotPositive);
      expect(err(run(p0: 0)), AveragePriceError.averageNotPositive);
      expect(err(run(p1: 0)), AveragePriceError.newPriceNotPositive);
      expect(err(run(t: 0)), AveragePriceError.targetNotPositive);
    });

    test('fractional holdings are kept exact', () {
      final r = ok(run(q: 2.5, p0: 10, p1: 8, t: 9));
      expect(r.quantity, closeTo(2.5, 1e-9));
      expect(r.wholeQuantity, 3);
    });
  });
}
