import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/core/format/app_number_format.dart';
import 'package:proportions_calculator/core/format/number_style.dart';

AppNumberFormat fmt(
  NumberStyle style, {
  CurrencyChoice currency = CurrencyChoice.none,
  int? decimals,
  String device = 'en-US',
}) => AppNumberFormat.resolve(
  deviceLocale: device,
  style: style,
  currency: currency,
  decimals: decimals,
);

class _Style {
  const _Style(this.style, this.sep, this.amount, this.plain, this.percent);
  final NumberStyle style;
  final String sep; // grouping character
  final String amount; // amount(1234567.891)
  final String plain; // plain(1234.5678)
  final String percent; // signedPercent(12.5)
}

const _styles = [
  _Style(NumberStyle.us, ',', '1,234,567.89', '1,234.5678', '+12.50%'),
  _Style(NumberStyle.indian, ',', '12,34,567.89', '1,234.5678', '+12.50%'),
  _Style(NumberStyle.german, '.', '1.234.567,89', '1.234,5678', '+12,50%'),
  _Style(
    NumberStyle.french,
    '\u202F',
    '1\u202F234\u202F567,89',
    '1\u202F234,5678',
    '+12,50%',
  ),
  _Style(NumberStyle.swiss, "'", "1'234'567.89", "1'234.5678", '+12.50%'),
];

void main() {
  currencyAffixTests();
  for (final c in _styles) {
    group(c.style.name, () {
      final f = fmt(c.style);
      test('amount, plain, percent, multiplier', () {
        expect(f.amount(1234567.891), c.amount);
        expect(f.plain(1234.5678), c.plain);
        expect(f.signedPercent(12.5), c.percent);
        expect(f.multiplier(1.25), '1${f.decimalSeparator}250\u00D7');
      });
      test('example text matches what intl produces', () {
        expect(c.style.example, c.amount);
      });
      test('signs are decided by value', () {
        expect(f.signedPercent(-3.1), startsWith('\u2212'));
        expect(
          f.signedPercent(0),
          isNot(anyOf(contains('+'), contains('\u2212'))),
        );
        expect(f.signedPercent(-0.001), isNot(contains('\u2212')));
        expect(f.signedAmount(250), startsWith('+'));
        expect(f.signedAmount(-1000), startsWith('\u2212'));
        expect(f.amount(-0.004), isNot(contains('\u2212')));
        expect(f.amount(-5), startsWith('\u2212'));
      });
      test('digits are Latin', () {
        final all = [
          f.amount(9876543.21),
          f.signedPercent(-7),
          f.plain(0.5),
          f.currencyAmount(1),
        ].join();
        expect(
          RegExp(r'[^\u0000-\u024F\u2000-\u206F\u2212\u00D7]').hasMatch(all),
          isFalse,
        );
      });
      test('parse round-trips amount output', () {
        expect(f.parse(f.amount(1234567.89)), 1234567.89);
        expect(f.parse(f.amount(-42.5)), -42.5);
      });
    });
  }

  test('french grouping character is the narrow no-break space', () {
    expect(fmt(NumberStyle.french).groupSeparator, '\u202F');
  });

  test('indian style groups 3;2;2', () {
    final f = fmt(NumberStyle.indian);
    expect(f.indianGrouping, isTrue);
    expect(f.amount(100000), '1,00,000.00');
  });

  group('currency symbols follow the style', () {
    test('us', () {
      final f = fmt(NumberStyle.us, currency: const CurrencyChoice.code('USD'));
      expect(f.currencyAmount(1234.5), r'$1,234.50');
      expect(f.currencyAmount(-1234.5), r'−$1,234.50');
      expect(f.signedAmount(250, withCurrency: true), r'+$250.00');
    });
    test('german puts the symbol after, with a no-break space', () {
      final f = fmt(
        NumberStyle.german,
        currency: const CurrencyChoice.code('EUR'),
      );
      expect(f.currencyAmount(1234.5), '1.234,50\u00A0€');
    });
    test('letter symbols get a space', () {
      final f = fmt(NumberStyle.us, currency: const CurrencyChoice.code('CHF'));
      expect(f.currencyAmount(5), 'CHF\u00A05.00');
    });
    test('none shows no symbol', () {
      expect(fmt(NumberStyle.us).currencyAmount(5), '5.00');
    });
  });

  group('decimals setting', () {
    test('Auto = currency standard', () {
      expect(
        fmt(
          NumberStyle.us,
          currency: const CurrencyChoice.code('JPY'),
        ).amount(1234.5),
        '1,235',
      );
      expect(
        fmt(
          NumberStyle.us,
          currency: const CurrencyChoice.code('KWD'),
        ).amount(1.5),
        '1.500',
      );
      expect(fmt(NumberStyle.us).amount(1.5), '1.50');
    });
    test('explicit decimals win', () {
      final f = fmt(
        NumberStyle.us,
        currency: const CurrencyChoice.code('JPY'),
        decimals: 3,
      );
      expect(f.amount(1.5), '1.500');
      expect(f.currencyAmount(1.5), '¥1.500');
    });
  });

  group('currency Auto from the device locale', () {
    final cases = <String, (String?, String?, int)>{
      'en-US': ('USD', r'$', 2),
      'en-GB': ('GBP', '£', 2),
      'ja-JP': ('JPY', '¥', 0),
      'de-DE': ('EUR', '€', 2),
      'mr-IN': ('INR', '₹', 2),
      'en': (null, null, 2),
      'xx-ZZ': (null, null, 2),
      '': (null, null, 2),
    };
    cases.forEach((tag, want) {
      test(tag.isEmpty ? '(empty)' : tag, () {
        final f = fmt(
          NumberStyle.auto,
          currency: CurrencyChoice.auto,
          device: tag,
        );
        expect(f.currencyCode, want.$1);
        expect(f.currencySymbol, want.$2);
        expect(f.amountDecimals, want.$3);
      });
    });

    test('Auto number style follows the device (de-DE, mr-IN)', () {
      expect(fmt(NumberStyle.auto, device: 'de-DE').amount(1234.5), '1.234,50');
      expect(
        fmt(NumberStyle.auto, device: 'mr-IN').amount(1234567.5),
        '12,34,567.50',
      );
    });

    test('en-GB with the style forced to German keeps GBP', () {
      final f = fmt(
        NumberStyle.german,
        currency: CurrencyChoice.auto,
        device: 'en-GB',
      );
      expect(f.currencyAmount(1234.5), '1.234,50\u00A0£');
    });
  });

  test('non-finite values do not throw', () {
    final f = fmt(NumberStyle.us);
    expect(f.amount(double.nan), '\u2013');
    expect(f.signedPercent(double.infinity), '\u2013');
  });
}

void currencyAffixTests() {
  group('currency affix', () {
    test('US puts \$ before the number', () {
      final f = AppNumberFormat.resolve(
        deviceLocale: 'en-US',
        style: NumberStyle.us,
        currency: const CurrencyChoice.code('USD'),
      );
      expect(f.currencyPrefix, r'$');
      expect(f.currencySuffix, isNull);
    });

    test('German puts € after the number, with a space', () {
      final f = AppNumberFormat.resolve(
        deviceLocale: 'en-US',
        style: NumberStyle.german,
        currency: const CurrencyChoice.code('EUR'),
      );
      expect(f.currencyPrefix, isNull);
      expect(f.currencySuffix, matches(RegExp(r'^\s€$')));
    });

    test('no currency gives no affix', () {
      final f = AppNumberFormat.resolve(
        deviceLocale: 'en-US',
        style: NumberStyle.us,
        currency: CurrencyChoice.none,
      );
      expect(f.currencyPrefix, isNull);
      expect(f.currencySuffix, isNull);
    });
  });
}
