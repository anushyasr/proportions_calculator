import '../../../core/tools/tool_form.dart';

import '../domain/split.dart' as domain;

enum SplitMode { percent, ratio }

/// One row of the shares list. [name] is `null` for the default
/// ("Share 1", numbered by position); [id] only identifies the row.
class ShareEntry {
  ShareEntry({required this.id, this.name, this.value});
  final int id;
  String? name;
  double? value;
}

/// Every input of the Split tool, separate from the widget.
class SplitForm extends ToolForm {
  SplitForm({
    this.mode = SplitMode.percent,
    this.total,
    List<ShareEntry>? shares,
  }) : _shares = shares ?? _defaultShares() {
    _nextId = _shares.fold(0, (m, s) => s.id >= m ? s.id + 1 : m);
  }

  static const int minShares = 2;
  static const int maxShares = 20;
  static const int maxNameLength = 24;

  static List<ShareEntry> _defaultShares() => [
    ShareEntry(id: 0, value: 50),
    ShareEntry(id: 1, value: 30),
    ShareEntry(id: 2, value: 20),
  ];

  /// Reads a saved form; anything unusable falls back to the default.
  factory SplitForm.fromJson(Object? json) {
    if (json is! Map) return SplitForm();
    double? num_(Object? v) => v is num && v.isFinite ? v.toDouble() : null;

    final mode =
        SplitMode.values.asNameMap()[json['mode']] ?? SplitMode.percent;
    final raw = json['shares'];
    List<ShareEntry>? shares;
    if (raw is List && raw.length >= minShares && raw.length <= maxShares) {
      final parsed = <ShareEntry>[];
      for (final item in raw) {
        if (item is! Map) break;
        final name = item['name'];
        parsed.add(
          ShareEntry(
            id: parsed.length,
            name: name is String && name.isNotEmpty
                ? (name.length > maxNameLength
                      ? name.substring(0, maxNameLength)
                      : name)
                : null,
            value: num_(item['value']),
          ),
        );
      }
      if (parsed.length == raw.length) shares = parsed;
    }
    return SplitForm(mode: mode, total: num_(json['total']), shares: shares);
  }

  SplitMode mode;
  double? total;
  final List<ShareEntry> _shares;
  int _nextId = 0;
  int _revision = 0;

  List<ShareEntry> get shares => List.unmodifiable(_shares);

  /// Changes when values were set from code, so fields re-read them.
  int get revision => _revision;

  /// Share values with empty fields counted as 0.
  List<double> get values => [for (final s in _shares) s.value ?? 0];

  /// Sum of the percents (percent mode).
  double get percentSum => values.fold(0, (a, b) => a + b);

  @override
  bool get isDefault {
    if (mode != SplitMode.percent || total != null) return false;
    if (_shares.length != 3) return false;
    const defaults = [50.0, 30.0, 20.0];
    for (var i = 0; i < 3; i++) {
      if (_shares[i].name != null || _shares[i].value != defaults[i]) {
        return false;
      }
    }
    return true;
  }

  bool get canAdd => _shares.length < maxShares;
  bool get canRemove => _shares.length > minShares;

  void setTotal(double? value) {
    if (value == total) return;
    total = value;
    notifyListeners();
  }

  void setValue(int index, double? value) {
    if (_shares[index].value == value) return;
    _shares[index].value = value;
    notifyListeners();
  }

  void setName(int index, String text) {
    final name = text.isEmpty ? null : text;
    if (_shares[index].name == name) return;
    _shares[index].name = name;
    notifyListeners();
  }

  void addShare() {
    if (!canAdd) return;
    _shares.add(
      ShareEntry(id: _nextId++, value: mode == SplitMode.percent ? 0 : 1),
    );
    _revision++;
    notifyListeners();
  }

  void removeShare(int index) {
    if (!canRemove) return;
    _shares.removeAt(index);
    _revision++;
    notifyListeners();
  }

  /// Equal percents (adding to exactly 100.00) or all parts 1.
  void splitEqually() {
    if (mode == SplitMode.percent) {
      final p = domain.equalPercents(_shares.length);
      for (var i = 0; i < _shares.length; i++) {
        _shares[i].value = p[i];
      }
    } else {
      for (final s in _shares) {
        s.value = 1;
      }
    }
    _revision++;
    notifyListeners();
  }

  /// Adds what is left of 100% to the last share.
  void addRemainderToLast() {
    final rest = 100 - percentSum;
    final last = _shares.last;
    last.value = (((last.value ?? 0) + rest) * 100).round() / 100;
    _revision++;
    notifyListeners();
  }

  /// Switches mode, converting the values and keeping names and count.
  void setMode(SplitMode value) {
    if (value == mode) return;
    if (value == SplitMode.ratio) {
      // The percents become the parts as they are.
      for (final s in _shares) {
        s.value ??= 0;
      }
    } else {
      final p =
          domain.ratioToPercents(values) ??
          domain.equalPercents(_shares.length);
      for (var i = 0; i < _shares.length; i++) {
        _shares[i].value = p[i];
      }
    }
    mode = value;
    _revision++;
    notifyListeners();
  }

  @override
  void reset() {
    mode = SplitMode.percent;
    total = null;
    _shares
      ..clear()
      ..addAll(_defaultShares());
    _nextId = _shares.length;
    _revision++;
    notifyListeners();
  }

  @override
  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'total': total,
    'shares': [
      for (final s in _shares) {'name': s.name, 'value': s.value},
    ],
  };
}
