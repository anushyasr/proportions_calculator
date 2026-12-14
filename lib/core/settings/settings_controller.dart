import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart' show ThemeMode;
import 'package:shared_preferences/shared_preferences.dart';

import '../format/app_number_format.dart';
import '../format/currency_data.dart';
import '../format/number_style.dart';

/// User settings with persistence. Load with [SettingsController.load] before
/// `runApp` so the first frame already uses the right theme.
class SettingsController extends ChangeNotifier {
  SettingsController._(this._prefs) {
    _load();
  }

  void _load() {
    rememberInputs = _readFlag(_kRemember);
    keepHistory = _readFlag(_kHistory);
    themeMode = _readTheme(_read(_kTheme));
    currency = _readCurrency(_read(_kCurrency));
    numberStyle = NumberStyle.parse(_read(_kStyle));
    decimals = _readDecimals(_read(_kDecimals));
  }

  /// A controller with defaults and an in-memory store (tests, previews).
  static Future<SettingsController> load([SharedPreferences? prefs]) async =>
      SettingsController._(prefs ?? await SharedPreferences.getInstance());

  static const _kRemember = 'settings.rememberInputs';
  static const _kHistory = 'settings.keepHistory';
  static const _kTheme = 'settings.theme';
  static const _kCurrency = 'settings.currency';
  static const _kStyle = 'settings.numberStyle';
  static const _kDecimals = 'settings.decimals';

  final SharedPreferences _prefs;

  late bool rememberInputs;
  late bool keepHistory;
  late ThemeMode themeMode;
  late CurrencyChoice currency;
  late NumberStyle numberStyle;

  /// Decimal places for amounts; `null` = Auto (the currency's standard).
  late int? decimals;

  /// A stored string, or `null` when missing or of the wrong type.
  String? _read(String key) {
    try {
      return _prefs.getString(key);
    } catch (_) {
      return null;
    }
  }

  /// A stored switch; on unless it was turned off.
  bool _readFlag(String key) {
    try {
      return _prefs.getBool(key) ?? true;
    } catch (_) {
      return true;
    }
  }

  Future<void> setRememberInputs(bool v) async {
    rememberInputs = v;
    notifyListeners();
    await _prefs.setBool(_kRemember, v);
  }

  Future<void> setKeepHistory(bool v) async {
    keepHistory = v;
    notifyListeners();
    await _prefs.setBool(_kHistory, v);
  }

  /// Forgets every setting, as on first launch.
  Future<void> resetAll() async {
    for (final key in const [
      _kRemember,
      _kHistory,
      _kTheme,
      _kCurrency,
      _kStyle,
      _kDecimals,
    ]) {
      await _prefs.remove(key);
    }
    _load();
    notifyListeners();
  }

  static ThemeMode _readTheme(String? v) => ThemeMode.values.firstWhere(
    (m) => m.name == v,
    orElse: () => ThemeMode.system,
  );

  static CurrencyChoice _readCurrency(String? v) {
    if (v == 'none') return CurrencyChoice.none;
    final info = currencyByCode(v);
    if (info != null && v == info.code) return CurrencyChoice.code(info.code);
    return CurrencyChoice.auto;
  }

  static int? _readDecimals(String? v) {
    final n = int.tryParse(v ?? '');
    return n != null && n >= 0 && n <= 4 ? n : null;
  }

  Future<void> setThemeMode(ThemeMode v) async {
    themeMode = v;
    notifyListeners();
    await _prefs.setString(_kTheme, v.name);
  }

  Future<void> setCurrency(CurrencyChoice v) async {
    currency = v;
    notifyListeners();
    await _prefs.setString(_kCurrency, v.storage);
  }

  Future<void> setNumberStyle(NumberStyle v) async {
    numberStyle = v;
    notifyListeners();
    await _prefs.setString(_kStyle, v.name);
  }

  /// `null` selects Auto.
  Future<void> setDecimals(int? v) async {
    decimals = v;
    notifyListeners();
    await _prefs.setString(_kDecimals, v?.toString() ?? 'auto');
  }

  AppNumberFormat? _cached;
  String? _cachedTag;

  /// The number format for the current settings and [deviceLocale] tag.
  AppNumberFormat numberFormatFor(String deviceLocale) {
    final c = _cached;
    if (c != null && _cachedTag == deviceLocale) return c;
    return _cached = AppNumberFormat.resolve(
      deviceLocale: deviceLocale,
      style: numberStyle,
      currency: currency,
      decimals: decimals,
    );
  }

  @override
  void notifyListeners() {
    _cached = null;
    super.notifyListeners();
  }
}
