import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/features/stock_change/presentation/price_change_form.dart';

void main() {
  test('toJson / fromJson round-trip', () {
    final form = PriceChangeForm(
      mode: PriceChangeMode.percent,
      start: 100,
      end: 87.5,
      percent: -12.5,
    );
    final back = PriceChangeForm.fromJson(form.toJson());
    expect(back.mode, PriceChangeMode.percent);
    expect(back.start, 100);
    expect(back.end, 87.5);
    expect(back.percent, -12.5);
  });

  test('a default form round-trips as default', () {
    expect(
      PriceChangeForm.fromJson(PriceChangeForm().toJson()).isDefault,
      true,
    );
  });

  test('corrupt or partial JSON falls back to defaults', () {
    for (final bad in <Object?>[null, 'x', 42, [], <String, Object?>{}]) {
      expect(PriceChangeForm.fromJson(bad).isDefault, isTrue, reason: '$bad');
    }
    final f = PriceChangeForm.fromJson({
      'mode': 'nonsense',
      'start': '100',
      'end': double.nan,
      'percent': 5,
    });
    expect(f.mode, PriceChangeMode.compare);
    expect(f.start, isNull);
    expect(f.end, isNull);
    expect(f.percent, 5);
  });

  test('keeps both modes values; reset restores defaults', () {
    final f = PriceChangeForm()
      ..setStart(100)
      ..setEnd(80)
      ..setMode(PriceChangeMode.percent)
      ..setPercent(10)
      ..setMode(PriceChangeMode.compare);
    expect(f.end, 80);
    expect(f.percent, 10);
    expect(f.isDefault, isFalse);
    f.reset();
    expect(f.isDefault, isTrue);
  });
}
