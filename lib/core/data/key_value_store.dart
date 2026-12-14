import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The string storage under the repositories.
abstract class KeyValueStore {
  String? read(String key);
  Future<void> write(String key, String value);
  Future<void> remove(String key);
}

class PrefsStore implements KeyValueStore {
  PrefsStore(this._prefs);

  final SharedPreferences _prefs;

  @override
  String? read(String key) {
    try {
      return _prefs.getString(key);
    } catch (e) {
      debugPrint('Ignoring stored "$key": $e');
      return null;
    }
  }

  @override
  Future<void> write(String key, String value) => _prefs.setString(key, value);

  @override
  Future<void> remove(String key) => _prefs.remove(key);
}

/// An in-memory store for tests.
class MemoryStore implements KeyValueStore {
  final Map<String, String> values = {};

  @override
  String? read(String key) => values[key];

  @override
  Future<void> write(String key, String value) async => values[key] = value;

  @override
  Future<void> remove(String key) async => values.remove(key);
}

/// Holds writes back for [delay], so typing does not write on every key.
/// [flush] writes what is waiting at once.
class DebouncedStore implements KeyValueStore {
  DebouncedStore(this._backend);

  static const delay = Duration(milliseconds: 400);

  final KeyValueStore _backend;
  final Map<String, String> _pending = {};
  final Map<String, Timer> _timers = {};

  @override
  String? read(String key) => _pending[key] ?? _backend.read(key);

  @override
  Future<void> write(String key, String value) async {
    _pending[key] = value;
    _timers[key]?.cancel();
    _timers[key] = Timer(delay, () => _commit(key));
  }

  @override
  Future<void> remove(String key) async {
    _timers.remove(key)?.cancel();
    _pending.remove(key);
    await _backend.remove(key);
  }

  Future<void> _commit(String key) async {
    _timers.remove(key)?.cancel();
    final value = _pending.remove(key);
    if (value != null) await _backend.write(key, value);
  }

  Future<void> flush() async {
    await Future.wait([for (final key in _pending.keys.toList()) _commit(key)]);
  }
}
