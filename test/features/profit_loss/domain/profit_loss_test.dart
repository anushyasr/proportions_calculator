import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/profit_loss/domain/profit_loss.dart';

ProfitLoss ok(ProfitLossOutcome o) {
  expect(o, isA<ProfitLoss>());
  return o as ProfitLoss;
}

ProfitLossError err(ProfitLossOutcome o) {
  expect(o, isA<ProfitLossFailure>());
  return (o as ProfitLossFailure).error;
}

ProfitLossOutcome run({
  TradeDirection d = TradeDirection.long,
  double? q = 100,
  double? entry = 50,
  double? exit = 55,
  TradeFee entryFee = const TradeFee.percent(0.1),
  TradeFee exitFee = const TradeFee.percent(0.1),
  double? tax,
}) => calculateTrade(
  direction: d,
  quantity: q,
  entryPrice: entry,
  exitPrice: exit,
  entryFee: entryFee,
  exitFee: exitFee,
  taxPercent: tax,
);

void main() {
  group('long', () {
    test(
      '100 × 50 → 55 with 0.1% fees: net 489.50, 9.78%, break-even 50.10',
      () {
        final r = ok(run());
        expect(r.entryFee, closeTo(5.0, 1e-9));
        expect(r.exitFee, closeTo(5.5, 1e-9));
        expect(r.grossPnl, closeTo(500, 1e-9));
        expect(r.totalFees, closeTo(10.5, 1e-9));
        expect(r.tax, 0);
        expect(r.netPnl, closeTo(489.5, 1e-9));
        expect(r.returnPercent.toStringAsFixed(2), '9.78');
        expect(r.breakEvenExitPrice!.toStringAsFixed(2), '50.10');
        expect(r.entryValue, 5000);
        expect(r.exitValue, 5500);
      },
    );

    test('tax 20% on a profit → net 391.60', () {
      final r = ok(run(tax: 20));
      expect(r.tax, closeTo(97.9, 1e-9));
      expect(r.netPnl, closeTo(391.6, 1e-9));
    });

    test('a loss pays no tax', () {
      final r = ok(run(exit: 45, tax: 20));
      expect(r.tax, 0);
      expect(r.netPnl, lessThan(0));
      expect(r.netPnl, closeTo(-500 - 5 - 4.5, 1e-9));
      expect(r.returnPercent, lessThan(0));
    });

    test('% and fixed fees mix', () {
      final r = ok(
        run(
          entryFee: const TradeFee.fixed(9.99),
          exitFee: const TradeFee.percent(0.5),
        ),
      );
      expect(r.entryFee, 9.99);
      expect(r.exitFee, closeTo(27.5, 1e-9));
      expect(r.netPnl, closeTo(500 - 9.99 - 27.5, 1e-9));
      // Break-even covers the buy fee, the fixed part and the sell %.
      final s = r.breakEvenExitPrice!;
      expect(100 * s * (1 - 0.005) - 5000 - 9.99, closeTo(0, 1e-9));
    });

    test('empty fees are 0', () {
      final r = ok(
        run(
          entryFee: const TradeFee.percent(),
          exitFee: const TradeFee.fixed(),
        ),
      );
      expect(r.totalFees, 0);
      expect(r.netPnl, 500);
      expect(r.breakEvenExitPrice, 50);
    });

    test('a sell fee of 100% or more has no break-even', () {
      final r = ok(run(exitFee: const TradeFee.percent(100)));
      expect(r.breakEvenExitPrice, isNull);
      final r2 = ok(run(exitFee: const TradeFee.percent(150)));
      expect(r2.breakEvenExitPrice, isNull);
    });

    test('selling at 0 is a total loss', () {
      final r = ok(run(exit: 0, entryFee: const TradeFee.percent()));
      expect(r.netPnl, -5000);
      expect(r.returnPercent, closeTo(-100, 1e-9));
    });
  });

  group('short', () {
    test(
      'sell 55, buy back 50, 0.1% fees: net 489.50, 8.90%, break-even 54.89',
      () {
        final r = ok(run(d: TradeDirection.short, entry: 55, exit: 50));
        expect(r.entryFee, closeTo(5.5, 1e-9));
        expect(r.exitFee, closeTo(5.0, 1e-9));
        expect(r.grossPnl, closeTo(500, 1e-9));
        expect(r.netPnl, closeTo(489.5, 1e-9));
        expect(r.returnPercent.toStringAsFixed(2), '8.90');
        expect(r.breakEvenExitPrice!.toStringAsFixed(2), '54.89');
        expect(r.entryValue, 5500);
        expect(r.exitValue, 5000);
      },
    );

    test('buying back higher is a loss, with no tax', () {
      final r = ok(run(d: TradeDirection.short, entry: 50, exit: 55, tax: 30));
      expect(r.tax, 0);
      expect(r.netPnl, lessThan(0));
      expect(r.grossPnl, -500);
    });

    test('tax applies to a short profit', () {
      final r = ok(run(d: TradeDirection.short, entry: 55, exit: 50, tax: 20));
      expect(r.netPnl, closeTo(391.6, 1e-9));
    });

    test('break-even is the exit price where net is 0', () {
      final r = ok(
        run(
          d: TradeDirection.short,
          entry: 55,
          exit: 50,
          entryFee: const TradeFee.fixed(7),
          exitFee: const TradeFee.percent(0.3),
        ),
      );
      final b = r.breakEvenExitPrice!;
      final check = ok(
        run(
          d: TradeDirection.short,
          entry: 55,
          exit: b,
          entryFee: const TradeFee.fixed(7),
          exitFee: const TradeFee.percent(0.3),
        ),
      );
      expect(check.netPnl, closeTo(0, 1e-9));
    });

    test('fees that eat the whole sale leave no break-even', () {
      final r = ok(
        run(
          d: TradeDirection.short,
          entry: 1,
          exit: 1,
          entryFee: const TradeFee.fixed(1000),
        ),
      );
      expect(r.breakEvenExitPrice, isNull);
    });
  });

  group('errors', () {
    test('missing and invalid inputs', () {
      expect(err(run(q: null)), ProfitLossError.quantityMissing);
      expect(err(run(entry: null)), ProfitLossError.entryMissing);
      expect(err(run(exit: null)), ProfitLossError.exitMissing);
      expect(err(run(q: 0)), ProfitLossError.quantityNotPositive);
      expect(err(run(entry: 0)), ProfitLossError.entryNotPositive);
      expect(err(run(exit: -1)), ProfitLossError.exitNegative);
      expect(
        err(run(entryFee: const TradeFee.percent(-1))),
        ProfitLossError.entryFeeNegative,
      );
      expect(
        err(run(exitFee: const TradeFee.fixed(-1))),
        ProfitLossError.exitFeeNegative,
      );
      expect(err(run(tax: 101)), ProfitLossError.taxOutOfRange);
      expect(err(run(tax: -1)), ProfitLossError.taxOutOfRange);
    });

    test('overflow is notFinite', () {
      expect(err(run(q: 1e308, entry: 1e308)), ProfitLossError.notFinite);
    });
  });
}
