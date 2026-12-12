import 'package:flutter_test/flutter_test.dart';
import 'package:proportions_calculator/core/format/app_number_format.dart';
import 'package:proportions_calculator/core/format/number_codec.dart';
import 'package:proportions_calculator/core/format/number_style.dart';

NumberCodec codecFor(
  NumberStyle s, {
  bool negative = false,
  int maxDecimals = 10,
}) => AppNumberFormat.resolve(
  deviceLocale: 'en-US',
  style: s,
).codec.copyWith(allowNegative: negative, maxDecimals: maxDecimals);

/// Simulates typing [keys] one character at a time with the caret at the end.
String type(NumberCodec c, String keys, {String start = ''}) {
  var text = start;
  for (final ch in keys.split('')) {
    final r = c.edit(
      oldText: text,
      newText: text + ch,
      newCaret: text.length + 1,
    );
    text = r.text;
  }
  return text;
}

/// One edit in the middle of text. `|` marks the caret in [before] / [after].
CodecEdit editAt(NumberCodec c, String before, String after) {
  final oldText = before.replaceAll('|', '');
  final newText = after.replaceAll('|', '');
  return c.edit(
    oldText: oldText,
    newText: newText,
    newCaret: after.indexOf('|'),
  );
}

String withCaret(CodecEdit r) =>
    '${r.text.substring(0, r.caret)}|${r.text.substring(r.caret)}';

void main() {
  const sepOf = {
    NumberStyle.us: (',', '.'),
    NumberStyle.indian: (',', '.'),
    NumberStyle.german: ('.', ','),
    NumberStyle.french: (' ', ','),
    NumberStyle.swiss: ("'", '.'),
  };

  group('typing groups as you type (all styles)', () {
    // keys (D = the decimal key) → expected text per style.
    const table = <String, Map<NumberStyle, String>>{
      '1': {},
      '1000': {
        NumberStyle.us: '1,000',
        NumberStyle.indian: '1,000',
        NumberStyle.german: '1.000',
        NumberStyle.french: '1\u202F000',
        NumberStyle.swiss: "1'000",
      },
      '1000000': {
        NumberStyle.us: '1,000,000',
        NumberStyle.indian: '10,00,000',
        NumberStyle.german: '1.000.000',
        NumberStyle.french: '1\u202F000\u202F000',
        NumberStyle.swiss: "1'000'000",
      },
      '1234567D89': {
        NumberStyle.us: '1,234,567.89',
        NumberStyle.indian: '12,34,567.89',
        NumberStyle.german: '1.234.567,89',
        NumberStyle.french: '1\u202F234\u202F567,89',
        NumberStyle.swiss: "1'234'567.89",
      },
      '123456789012345678': {
        // Capped at 15 integer digits.
        NumberStyle.us: '123,456,789,012,345',
        NumberStyle.indian: '12,34,56,78,90,12,345',
        NumberStyle.german: '123.456.789.012.345',
        NumberStyle.french: '123\u202F456\u202F789\u202F012\u202F345',
        NumberStyle.swiss: "123'456'789'012'345",
      },
    };
    // Style-independent results (D = decimal char of the style).
    const plain = <String, String>{
      '0': '0',
      '0D5': '0D5',
      'D5': '0D5',
      '007': '7',
      '00': '0',
      '12D': '12D',
      '12D34D5': '12D345',
    };
    for (final style in sepOf.keys) {
      final d = sepOf[style]!.$2;
      table.forEach((keys, per) {
        test('${style.name}: "$keys"', () {
          final c = codecFor(style);
          final want = per[style] ?? keys.replaceAll('D', d);
          expect(type(c, keys.replaceAll('D', d)), want);
        });
      });
      plain.forEach((keys, want) {
        test('${style.name}: "$keys"', () {
          final c = codecFor(style);
          expect(type(c, keys.replaceAll('D', d)), want.replaceAll('D', d));
        });
      });
    }
  });

  group('decimal key', () {
    test('either key is the decimal in comma styles', () {
      for (final s in [NumberStyle.german, NumberStyle.french]) {
        final c = codecFor(s);
        expect(type(c, '12.5'), '12,5');
        expect(type(c, '12,5'), '12,5');
      }
    });
    test('a typed comma is ignored in dot styles', () {
      for (final s in [NumberStyle.us, NumberStyle.indian, NumberStyle.swiss]) {
        final c = codecFor(s);
        expect(type(c, '12,5'), '125');
        expect(type(c, '12.5'), '12.5');
      }
    });
    test('second decimal key is ignored', () {
      expect(type(codecFor(NumberStyle.us), '1.2.3'), '1.23');
      expect(type(codecFor(NumberStyle.german), '1,2,3'), '1,23');
    });
    test('german: group dots in the text are not mistaken for the decimal', () {
      final c = codecFor(NumberStyle.german);
      // "1.234" + typing "." must become the decimal separator? No: the text
      // already holds the group; the typed key becomes the decimal.
      expect(type(c, '.', start: '1.234'), '1.234,');
    });
  });

  group('max decimals / negatives', () {
    test('maxDecimals truncates', () {
      expect(type(codecFor(NumberStyle.us, maxDecimals: 2), '1.2345'), '1.23');
    });
    test('maxDecimals 0 removes the decimal key', () {
      expect(type(codecFor(NumberStyle.us, maxDecimals: 0), '1.5'), '15');
    });
    test('negative only when allowed and only at the start', () {
      final on = codecFor(NumberStyle.us, negative: true);
      final off = codecFor(NumberStyle.us);
      expect(type(on, '-1234.5'), '-1,234.5');
      expect(type(on, '12-3'), '123');
      expect(type(on, '--5'), '-5');
      expect(type(off, '-1234'), '1,234');
      expect(type(on, '−5'), '-5');
    });
    test('lone minus is kept while typing and parses to null', () {
      final on = codecFor(NumberStyle.us, negative: true);
      expect(type(on, '-'), '-');
      expect(on.parse('-'), isNull);
    });
  });

  group('caret', () {
    final us = codecFor(NumberStyle.us);
    test('typing a digit that creates a group keeps the caret at the end', () {
      expect(withCaret(editAt(us, '999|', '9999|')), '9,999|');
    });
    test('insert in the middle', () {
      expect(withCaret(editAt(us, '1|,234', '19|,234')), '19|,234');
      expect(withCaret(editAt(us, '1,2|34', '1,25|34')), '12,5|34');
    });
    test('leading zero typed before digits is dropped, caret stays at 0', () {
      expect(withCaret(editAt(us, '|1,234', '0|1,234')), '|1,234');
    });
    test('delete a digit in the middle', () {
      expect(withCaret(editAt(us, '1,234,5|67', '1,234,|67')), '123,4|67');
    });
    test('delete a digit at the end', () {
      expect(withCaret(editAt(us, '1,234,567|', '1,234,56|')), '123,456|');
    });
    test('backspace over a group separator deletes the digit before it', () {
      expect(withCaret(editAt(us, '1,|234', '1|234')), '|234');
      expect(withCaret(editAt(us, '12,345,|678', '12,345|678')), '1,234|,678');
    });
    test('backspace over the separator in german style', () {
      final de = codecFor(NumberStyle.german);
      expect(withCaret(editAt(de, '1.234.|567', '1.234|567')), '123|.567');
    });
    test('deleting a selection range', () {
      expect(editAt(us, '1,234,567', '1|567').text, '1,567');
    });
    test('indian grouping regroups after delete', () {
      final inr = codecFor(NumberStyle.indian);
      expect(editAt(inr, '10,00,000|', '10,00,00|').text, '1,00,000');
    });
    test('typing the decimal key in the middle keeps the caret after it', () {
      expect(withCaret(editAt(us, '12|34', '12.|34')), '12.|34');
    });
  });

  group('paste', () {
    String paste(
      NumberStyle s,
      String clip, {
      bool neg = false,
      String into = '',
    }) {
      final c = codecFor(s, negative: neg);
      final r = c.edit(oldText: into, newText: clip, newCaret: clip.length);
      return r.rejected ? '<rejected>' : r.text;
    }

    const table = <(NumberStyle, String, String)>[
      (NumberStyle.us, '1,234.5', '1,234.5'),
      (NumberStyle.us, '1234567', '1,234,567'),
      (NumberStyle.us, '₹ 12,34,567', '1,234,567'),
      (NumberStyle.us, r'$1,234.50', '1,234.50'),
      (NumberStyle.us, '1.234,5', '1,234.5'),
      (NumberStyle.us, '12,5', '12.5'),
      (NumberStyle.us, '1,234', '1,234'),
      (NumberStyle.us, '1 234 567', '1,234,567'),
      (NumberStyle.us, 'abc', '<rejected>'),
      (NumberStyle.us, '', ''),
      (NumberStyle.indian, '₹ 12,34,567', '12,34,567'),
      (NumberStyle.indian, '1,234,567.89', '12,34,567.89'),
      (NumberStyle.german, '1,234.5', '1.234,5'),
      (NumberStyle.german, '1.234', '1.234'),
      (NumberStyle.german, '1.234,56', '1.234,56'),
      (NumberStyle.german, '12.5', '12,5'),
      (NumberStyle.french, '1 234,5', '1 234,5'),
      (NumberStyle.french, '1 234,5', '1 234,5'),
      (NumberStyle.swiss, "1'234.5", "1'234.5"),
      (NumberStyle.swiss, '1’234.5', "1'234.5"),
    ];
    for (final (s, clip, want) in table) {
      test('${s.name}: "$clip"', () {
        expect(paste(s, clip), want);
      });
    }

    test('negative paste only when allowed', () {
      expect(paste(NumberStyle.us, '-1,234.5', neg: true), '-1,234.5');
      expect(paste(NumberStyle.us, '-1,234.5'), '1,234.5');
      expect(paste(NumberStyle.us, '(1,234.50)', neg: true), '-1,234.50');
      expect(paste(NumberStyle.us, '−5', neg: true), '-5');
    });
    test('paste replaces a selection and lands mid-string', () {
      final c = codecFor(NumberStyle.us);
      // "12|34" + paste "9,876" → 12 + 9876 + 34
      final r = c.edit(
        oldText: '1,234',
        newText: '1,2${'9,876'}34',
        newCaret: 8,
      );
      expect(r.text, '12,987,634');
      expect(r.caret, 8);
    });
    test('over-long or odd paste never throws', () {
      final c = codecFor(NumberStyle.us);
      for (final clip in [
        '9' * 40,
        '....',
        ',,,,',
        '-',
        '1e5',
        '١٢٣',
        '1.2.3.4',
        '--',
      ]) {
        expect(
          () => c.edit(oldText: '', newText: clip, newCaret: clip.length),
          returnsNormally,
          reason: clip,
        );
      }
      final r = c.edit(oldText: '', newText: '9' * 40, newCaret: 40);
      expect(r.text.replaceAll(',', '').length, NumberCodec.maxIntDigits);
    });
    test('Arabic-Indic digits are converted', () {
      expect(paste(NumberStyle.us, '١٢٣٤'), '1,234');
    });
  });

  group('parse', () {
    test('empty and partial text give null', () {
      final c = codecFor(NumberStyle.us, negative: true);
      for (final t in ['', '-', '.', '-.', ' ']) {
        expect(c.parse(t), isNull, reason: '"$t"');
      }
    });
    test('trailing decimal separator parses', () {
      expect(codecFor(NumberStyle.us).parse('12.'), 12);
      expect(codecFor(NumberStyle.german).parse('12,'), 12);
    });
    test('per style', () {
      expect(codecFor(NumberStyle.us).parse('1,234,567.89'), 1234567.89);
      expect(codecFor(NumberStyle.indian).parse('12,34,567.89'), 1234567.89);
      expect(codecFor(NumberStyle.german).parse('1.234.567,89'), 1234567.89);
      expect(codecFor(NumberStyle.french).parse('1 234 567,89'), 1234567.89);
      expect(codecFor(NumberStyle.swiss).parse("1'234'567.89"), 1234567.89);
      expect(codecFor(NumberStyle.us, negative: true).parse('-0.5'), -0.5);
    });
  });

  group('round trip: format → parse', () {
    const values = <double>[
      0,
      1,
      12,
      123,
      999,
      1000,
      1234,
      12345.5,
      100000,
      1234567.89,
      0.5,
      0.001,
      0.125,
      98765432.1,
      123456789012345,
      -1,
      -1234.5,
      -9876543.21,
    ];
    for (final s in sepOf.keys) {
      test(s.name, () {
        final c = codecFor(s, negative: true);
        for (final v in values) {
          final text = c.formatValue(v);
          expect(c.parse(text), v, reason: '$v → "$text"');
          // Typing the formatted text back yields the same text.
          expect(
            type(c, text.replaceAll(sepOf[s]!.$1, '')),
            text,
            reason: '$v',
          );
        }
      });
    }
    test('formatValue edge cases', () {
      final c = codecFor(NumberStyle.us, negative: true);
      expect(c.formatValue(null), '');
      expect(c.formatValue(double.nan), '');
      expect(c.formatValue(-0.0), '0');
      expect(c.formatValue(2.50), '2.5');
      expect(c.formatValue(1e21), '');
    });
  });
}
