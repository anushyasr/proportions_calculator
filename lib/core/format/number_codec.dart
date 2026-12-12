import 'dart:math' as math;

/// A value after an edit: the new text and where the caret goes.
typedef CodecEdit = ({String text, int caret, bool rejected});

/// Pure-Dart codec behind the number input field. It groups digits as the
/// user types, keeps the caret in the right place, understands the decimal key
/// of the keyboard and parses what it produced (and pasted text).
///
/// Text handled by the codec is "canonical": an optional leading `-`, integer
/// digits (grouped), and optionally the decimal separator plus fraction
/// digits. Group separators are cosmetic and never stored.
class NumberCodec {
  const NumberCodec({
    required this.decimalSeparator,
    required this.groupSeparator,
    this.indianGrouping = false,
    this.allowNegative = true,
    this.maxDecimals = 10,
  });

  final String decimalSeparator;
  final String groupSeparator;

  /// 3;2;2 grouping (`12,34,567`) instead of 3;3;3.
  final bool indianGrouping;
  final bool allowNegative;

  /// Fraction digits kept while typing. 0 removes the decimal key.
  final int maxDecimals;

  /// Most integer digits accepted, so a `double` stays exact enough.
  static const int maxIntDigits = 15;

  NumberCodec copyWith({bool? allowNegative, int? maxDecimals}) => NumberCodec(
    decimalSeparator: decimalSeparator,
    groupSeparator: groupSeparator,
    indianGrouping: indianGrouping,
    allowNegative: allowNegative ?? this.allowNegative,
    maxDecimals: maxDecimals ?? this.maxDecimals,
  );

  // ---------------------------------------------------------------- format

  /// Inserts group separators into [digits] (no sign, no fraction).
  String groupDigits(String digits) {
    if (digits.length <= 3) return digits;
    final buf = <String>[];
    var end = digits.length;
    var size = 3;
    while (end > 0) {
      final start = math.max(0, end - size);
      buf.add(digits.substring(start, end));
      end = start;
      if (indianGrouping) size = 2;
    }
    return buf.reversed.join(groupSeparator);
  }

  /// Formats [value] for the input field: grouped, up to [maxDecimals]
  /// fraction digits, no trailing zeros. `null` and non-finite give `''`.
  String formatValue(double? value, {int? decimals}) {
    if (value == null || !value.isFinite) return '';
    final d = decimals ?? maxDecimals;
    var s = value.abs().toStringAsFixed(d);
    if (s.contains('e')) return '';
    var intPart = s;
    var frac = '';
    final dot = s.indexOf('.');
    if (dot >= 0) {
      intPart = s.substring(0, dot);
      frac = s.substring(dot + 1).replaceFirst(RegExp(r'0+$'), '');
    }
    final negative =
        value < 0 && (intPart.contains(RegExp('[1-9]')) || frac.isNotEmpty);
    s =
        '${negative ? '-' : ''}${groupDigits(intPart)}'
        '${frac.isEmpty ? '' : decimalSeparator + frac}';
    return s;
  }

  // ----------------------------------------------------------------- parse

  /// Parses field text (our own output, or a typed partial). Returns `null`
  /// for empty text, a lone sign or a lone decimal separator.
  double? parse(String text) {
    final c = _scan(text);
    if (c.whole.isEmpty && (c.frac == null || c.frac!.isEmpty)) return null;
    final body =
        '${c.whole.isEmpty ? '0' : c.whole}'
        '${c.frac == null || c.frac!.isEmpty ? '' : '.${c.frac}'}';
    final v = double.tryParse(body);
    if (v == null) return null;
    return c.negative && v != 0 ? -v : v;
  }

  /// Turns pasted text into canonical typed form (using this codec's decimal
  /// separator), or `null` when it holds no digits. Currency symbols, letters
  /// and spaces are ignored; the decimal separator is inferred when the paste
  /// uses another style (`1.234,5` pasted into an English-style field).
  String? normalizePaste(String raw) {
    // Sign: a minus before the first digit, or accounting parentheses.
    final firstDigit = raw.indexOf(RegExp(r'[0-9٠-٩۰-۹०-९]'));
    if (firstDigit < 0) return null;
    final head = raw.substring(0, firstDigit);
    final negative =
        head.contains('-') ||
        head.contains('−') ||
        (head.contains('(') && raw.contains(')'));

    final buf = StringBuffer();
    for (final r in raw.runes) {
      final ch = String.fromCharCode(r);
      if (_digitValue(ch) != null || '.,'.contains(ch)) buf.write(ch);
    }
    final body = buf.toString();
    final dots = '.'.allMatches(body).length;
    final commas = ','.allMatches(body).length;

    String? decimalChar;
    if (dots > 0 && commas > 0) {
      final lastDot = body.lastIndexOf('.');
      final lastComma = body.lastIndexOf(',');
      decimalChar = lastDot > lastComma ? '.' : ',';
      if (decimalChar == '.' ? dots > 1 : commas > 1) return null;
    } else if (dots + commas == 1) {
      final k = dots == 1 ? '.' : ',';
      final after = body.length - body.indexOf(k) - 1;
      if (k == decimalSeparator) {
        decimalChar = k;
      } else if (k == groupSeparator) {
        decimalChar = after == 3 ? null : k;
      } else {
        decimalChar = after == 3 ? null : k;
      }
    }

    final out = StringBuffer();
    var seenDecimal = false;
    for (final r in body.runes) {
      final ch = String.fromCharCode(r);
      final d = _digitValue(ch);
      if (d != null) {
        out.write(d);
      } else if (ch == decimalChar && !seenDecimal) {
        seenDecimal = true;
        out.write(decimalSeparator);
      }
    }
    final text = out.toString();
    if (text.isEmpty) return null;
    return '${negative ? '-' : ''}$text';
  }

  // ------------------------------------------------------------------ edit

  /// Applies an edit: [oldValue] → [newText] with the caret at [newCaret].
  /// Returns the formatted text and the caret. `rejected` is true when pasted
  /// text held no number (the old text is returned unchanged).
  CodecEdit edit({
    required String oldText,
    required String newText,
    required int newCaret,
  }) {
    final o = oldText;
    final n = newText;
    final caret = newCaret.clamp(0, n.length);

    // Locate the edit: n = o[0:p] + inserted + o[o.length - s:].
    var s = n.length - caret;
    if (s > o.length || !o.endsWith(n.substring(caret))) {
      s = 0;
      while (s < o.length &&
          s < n.length &&
          o[o.length - 1 - s] == n[n.length - 1 - s]) {
        s++;
      }
    }
    var p = 0;
    final maxP = math.min(o.length - s, n.length - s);
    while (p < maxP && o[p] == n[p]) {
      p++;
    }
    final inserted = n.substring(p, n.length - s);
    final removed = o.substring(p, o.length - s);
    var prefix = o.substring(0, p);
    final suffix = o.substring(o.length - s);

    // Backspace over a group separator removes the digit before it.
    if (inserted.isEmpty &&
        removed.isNotEmpty &&
        removed.split('').every(_isGroupLike)) {
      var q = p - 1;
      while (q >= 0 && _digitValue(o[q]) == null && o[q] != decimalSeparator) {
        q--;
      }
      if (q < 0) {
        return (text: o, caret: p.clamp(0, o.length), rejected: false);
      }
      prefix = o.substring(0, q);
      return _rebuild(prefix, '', o.substring(q + 1), kind: _Mid.none);
    }

    if (inserted.length > 1) {
      final pasted = normalizePaste(inserted);
      if (pasted == null) {
        return (text: o, caret: p.clamp(0, o.length), rejected: true);
      }
      return _rebuild(prefix, pasted, suffix, kind: _Mid.paste);
    }
    return _rebuild(prefix, inserted, suffix, kind: _Mid.key);
  }

  bool _isGroupLike(String c) =>
      c == groupSeparator ||
      c == ' ' ||
      c == ' ' ||
      c == ' ' ||
      c == "'" ||
      c == '’';

  CodecEdit _rebuild(
    String prefix,
    String mid,
    String suffix, {
    required _Mid kind,
  }) {
    final st = _Canon();
    _feed(st, prefix, _Mode.strict);
    _feed(st, mid, kind == _Mid.key ? _Mode.key : _Mode.strict);
    final cursorCount = st.count;
    _feed(st, suffix, _Mode.strict);
    return _render(st, cursorCount);
  }

  CodecEdit _render(_Canon st, int cursorCount) {
    var count = cursorCount;
    final signLen = st.negative ? 1 : 0;
    var intDigits = st.whole;

    // Strip leading zeros ("007" -> "7"), keep a single "0".
    var stripped = 0;
    while (intDigits.length > 1 && intDigits.startsWith('0')) {
      if (signLen + stripped < cursorCount) count--;
      intDigits = intDigits.substring(1);
      stripped++;
    }
    // ".5" -> "0.5"
    if (intDigits.isEmpty && st.frac != null) {
      intDigits = '0';
      if (count > signLen) count++;
    }

    final text = StringBuffer()
      ..write(st.negative ? '-' : '')
      ..write(groupDigits(intDigits));
    if (st.frac != null) text.write('$decimalSeparator${st.frac}');
    final out = text.toString();

    // Map "significant chars before the caret" to an offset in the text.
    var pos = 0;
    var seen = 0;
    while (seen < count && pos < out.length) {
      if (out[pos] != groupSeparator) seen++;
      pos++;
    }
    return (text: out, caret: pos, rejected: false);
  }

  void _feed(_Canon st, String chars, _Mode mode) {
    for (final r in chars.runes) {
      final ch = String.fromCharCode(r);
      final d = _digitValue(ch);
      if (d != null) {
        if (st.frac != null) {
          if (st.frac!.length < maxDecimals) {
            st.frac = '${st.frac}$d';
            st.count++;
          }
        } else if (st.whole.length < maxIntDigits) {
          st.whole = '${st.whole}$d';
          st.count++;
        }
        continue;
      }
      if (ch == '-' || ch == '−') {
        if (allowNegative &&
            !st.negative &&
            st.whole.isEmpty &&
            st.frac == null) {
          st.negative = true;
          st.count++;
        }
        continue;
      }
      final isDecimal = mode == _Mode.key
          ? (ch == decimalSeparator || (decimalSeparator == ',' && ch == '.'))
          : ch == decimalSeparator;
      if (isDecimal && st.frac == null && maxDecimals > 0) {
        st.frac = '';
        st.count++;
      }
      // Anything else (group separators, spaces, letters, `,` in `.` styles)
      // is dropped.
    }
  }

  static int? _digitValue(String ch) {
    final c = ch.codeUnitAt(0);
    if (c >= 0x30 && c <= 0x39) return c - 0x30;
    if (c >= 0x0660 && c <= 0x0669) return c - 0x0660;
    if (c >= 0x06F0 && c <= 0x06F9) return c - 0x06F0;
    if (c >= 0x0966 && c <= 0x096F) return c - 0x0966;
    return null;
  }

  _Canon _scan(String text) {
    final st = _Canon();
    _feed(st, text, _Mode.strict);
    return st;
  }
}

enum _Mode { strict, key }

enum _Mid { none, key, paste }

class _Canon {
  bool negative = false;
  String whole = '';
  String? frac;
  int count = 0;
}
