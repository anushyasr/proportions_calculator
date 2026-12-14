import '../../../core/tools/tool_form.dart';

/// Which question the Average price tool answers.
enum AveragePriceMode { buys, target }

/// One buy row. [id] only identifies the row (for keys).
class BuyEntry {
  BuyEntry({required this.id, this.quantity, this.price});
  final int id;
  double? quantity;
  double? price;
}

/// Every input of the Average price tool, separate from the widget.
///
/// Both modes keep their own values. [revision] goes up whenever values are
/// set from code (reset, add / remove row), so fields re-read them.
class AveragePriceForm extends ToolForm {
  AveragePriceForm({
    this.mode = AveragePriceMode.buys,
    List<BuyEntry>? buys,
    this.fees,
    this.heldQuantity,
    this.heldAverage,
    this.newPrice,
    this.target,
  }) : _buys = buys ?? _defaultBuys() {
    _nextId = _buys.fold(0, (m, b) => b.id >= m ? b.id + 1 : m);
  }

  static const int minBuys = 1;
  static const int maxBuys = 20;
  static const int defaultBuys = 2;

  static List<BuyEntry> _defaultBuys() => [
    for (var i = 0; i < defaultBuys; i++) BuyEntry(id: i),
  ];

  /// Reads a saved form; anything missing or of the wrong type falls back to
  /// the default for that input.
  factory AveragePriceForm.fromJson(Object? json) {
    if (json is! Map) return AveragePriceForm();
    double? number(Object? v) => v is num && v.isFinite ? v.toDouble() : null;

    List<BuyEntry>? buys;
    final raw = json['buys'];
    if (raw is List && raw.length >= minBuys && raw.length <= maxBuys) {
      final parsed = <BuyEntry>[];
      for (final item in raw) {
        if (item is! Map) break;
        parsed.add(
          BuyEntry(
            id: parsed.length,
            quantity: number(item['quantity']),
            price: number(item['price']),
          ),
        );
      }
      if (parsed.length == raw.length) buys = parsed;
    }
    return AveragePriceForm(
      mode:
          AveragePriceMode.values.asNameMap()[json['mode']] ??
          AveragePriceMode.buys,
      buys: buys,
      fees: number(json['fees']),
      heldQuantity: number(json['heldQuantity']),
      heldAverage: number(json['heldAverage']),
      newPrice: number(json['newPrice']),
      target: number(json['target']),
    );
  }

  AveragePriceMode mode;
  final List<BuyEntry> _buys;
  double? fees;
  double? heldQuantity;
  double? heldAverage;
  double? newPrice;
  double? target;
  int _nextId = 0;
  int _revision = 0;

  List<BuyEntry> get buys => List.unmodifiable(_buys);

  /// Changes when values were set from code, so fields re-read them.
  int get revision => _revision;

  bool get canAdd => _buys.length < maxBuys;
  bool get canRemove => _buys.length > minBuys;

  /// True when nothing differs from a fresh form.
  @override
  bool get isDefault =>
      mode == AveragePriceMode.buys &&
      _buys.length == defaultBuys &&
      _buys.every((b) => b.quantity == null && b.price == null) &&
      fees == null &&
      heldQuantity == null &&
      heldAverage == null &&
      newPrice == null &&
      target == null;

  void setMode(AveragePriceMode value) {
    if (value == mode) return;
    mode = value;
    notifyListeners();
  }

  void setQuantity(int index, double? value) {
    if (_buys[index].quantity == value) return;
    _buys[index].quantity = value;
    notifyListeners();
  }

  void setPrice(int index, double? value) {
    if (_buys[index].price == value) return;
    _buys[index].price = value;
    notifyListeners();
  }

  void setFees(double? value) {
    if (value == fees) return;
    fees = value;
    notifyListeners();
  }

  void setHeldQuantity(double? value) {
    if (value == heldQuantity) return;
    heldQuantity = value;
    notifyListeners();
  }

  void setHeldAverage(double? value) {
    if (value == heldAverage) return;
    heldAverage = value;
    notifyListeners();
  }

  void setNewPrice(double? value) {
    if (value == newPrice) return;
    newPrice = value;
    notifyListeners();
  }

  void setTarget(double? value) {
    if (value == target) return;
    target = value;
    notifyListeners();
  }

  void addBuy() {
    if (!canAdd) return;
    _buys.add(BuyEntry(id: _nextId++));
    _revision++;
    notifyListeners();
  }

  void removeBuy(int index) {
    if (!canRemove) return;
    _buys.removeAt(index);
    _revision++;
    notifyListeners();
  }

  @override
  void reset() {
    mode = AveragePriceMode.buys;
    _buys
      ..clear()
      ..addAll(_defaultBuys());
    _nextId = _buys.length;
    fees = null;
    heldQuantity = null;
    heldAverage = null;
    newPrice = null;
    target = null;
    _revision++;
    notifyListeners();
  }

  @override
  Map<String, Object?> toJson() => {
    'mode': mode.name,
    'buys': [
      for (final b in _buys) {'quantity': b.quantity, 'price': b.price},
    ],
    'fees': fees,
    'heldQuantity': heldQuantity,
    'heldAverage': heldAverage,
    'newPrice': newPrice,
    'target': target,
  };
}
