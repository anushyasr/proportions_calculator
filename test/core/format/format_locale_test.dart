import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/core/format/format_locale.dart';
import 'package:proportions_calculator/core/format/app_number_format.dart';

class _Case {
  const _Case(
    this.tag,
    this.locale, [
    this.amount,
    this.plus,
    this.minus,
    this.plain,
  ]);
  final String tag;
  final String locale;
  final String? amount, plus, minus, plain;
}

const _cases = [
  _Case('en-US', 'en_US', '2,500,000.00', '+5.00%', '−3.10%', '2.5'),
  _Case('en-IN', 'en_IN', '25,00,000.00', '+5.00%', '−3.10%', '2.5'),
  _Case('mr-IN', 'en_IN', '25,00,000.00', '+5.00%', '−3.10%', '2.5'),
  _Case('bn-IN', 'en_IN'),
  _Case('ar-EG', 'en'),
  _Case('de-DE', 'de', '2.500.000,00', '+5,00%', '−3,10%', '2,5'),
  _Case('fr-FR', 'fr'),
  _Case('haw-US', 'haw'),
  _Case('en-XA', 'en'),
  _Case('xx-YY', 'en'),
];

void main() {
  final latin = RegExp(r'^[0-9.,\s  +%−\-’’]+$');
  for (final c in _cases) {
    test(c.tag, () {
      final l = resolveFormatLocale(c.tag);
      expect(l, c.locale);
      final f = AppNumberFormat.resolve(deviceLocale: c.tag);
      final out = {
        'amount': f.amount(2500000),
        'plus': f.signedPercent(5),
        'minus': f.signedPercent(-3.1),
        'tiny': f.signedPercent(-0.001),
        'plain': f.plain(2.5),
      };
      out.forEach((k, v) {
        expect(latin.hasMatch(v), isTrue, reason: '$k=$v');
      });
      expect(out['plus'], startsWith('+'));
      expect(out['minus'], startsWith('−'));
      expect(out['tiny'], isNot(contains('−')));
      expect(out['tiny'], isNot(contains('+')));
      if (c.amount != null) expect(out['amount'], c.amount);
      if (c.plus != null) expect(out['plus'], c.plus);
      if (c.minus != null) expect(out['minus'], c.minus);
      if (c.plain != null) expect(out['plain'], c.plain);
    });
  }

  test('never throws on junk', () {
    for (final t in ['', 'x', '---', 'und', 'zz_ZZ_ZZ']) {
      expect(() => resolveFormatLocale(t), returnsNormally);
    }
  });

  test('zero after rounding has no sign', () {
    final f = AppNumberFormat.resolve(deviceLocale: 'en-US');
    expect(f.signedAmount(-0.004), '0.00');
    expect(f.signedAmount(-0.005), '\u22120.01');
  });
}
