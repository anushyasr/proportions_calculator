import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../tools/tool_form.dart';
import '../tools/tool_registry.dart';
import 'history_entry.dart';
import 'key_value_store.dart';

/// Recent and saved calculations, newest first, persisted as one JSON list.
///
/// An entry is either recent or saved. Saved entries never expire.
class HistoryController extends ChangeNotifier {
  HistoryController(this._store, {DateTime Function()? now})
    : _now = now ?? DateTime.now {
    _load();
  }

  static const storageKey = 'history.v1';
  static const int maxRecent = 50;
  static const int maxSaved = 200;

  final KeyValueStore _store;
  final DateTime Function() _now;
  final List<HistoryEntry> _entries = [];
  int _sequence = 0;

  DateTime get now => _now();

  List<HistoryEntry> get recent => [
    for (final e in _entries)
      if (!e.saved) e,
  ];

  List<HistoryEntry> get saved => [
    for (final e in _entries)
      if (e.saved) e,
  ];

  /// Skips (with a debug log) anything unreadable.
  void _load() {
    final raw = _store.read(storageKey);
    if (raw == null) return;
    Object? json;
    try {
      json = jsonDecode(raw);
    } on FormatException catch (e) {
      debugPrint('Ignoring corrupt history: $e');
    }
    if (json is! List) return;
    for (final item in json) {
      final entry = HistoryEntry.fromJson(item);
      if (entry == null || _identity(entry.toolId, entry.form) == null) {
        debugPrint('Skipping an unreadable history entry');
        continue;
      }
      _insert(entry);
    }
    _trim();
  }

  /// What makes [form] unique for its tool, or `null` for an unknown tool or
  /// a form that cannot be read.
  static Map<String, Object?>? _identity(
    String toolId,
    Map<String, Object?> form,
  ) {
    try {
      return toolById(toolId)?.createForm(form).identity;
    } catch (e) {
      debugPrint('Unreadable "$toolId" form: $e');
      return null;
    }
  }

  bool _same(HistoryEntry e, String toolId, Map<String, Object?>? identity) =>
      e.toolId == toolId && jsonEquals(_identity(toolId, e.form), identity);

  /// The saved entry with these inputs, or `null`.
  HistoryEntry? savedMatch(String toolId, Map<String, Object?> form) {
    final identity = _identity(toolId, form);
    for (final e in _entries) {
      if (e.saved && _same(e, toolId, identity)) return e;
    }
    return null;
  }

  /// Adds a recent, unless these inputs are already saved or are the tool's
  /// latest recent. An older identical recent moves to the top.
  void record(String toolId, Map<String, Object?> form) {
    final identity = _identity(toolId, form);
    if (identity == null || savedMatch(toolId, form) != null) return;
    final latest = recent.where((e) => e.toolId == toolId).firstOrNull;
    if (latest != null && _same(latest, toolId, identity)) return;
    _entries.removeWhere((e) => !e.saved && _same(e, toolId, identity));
    _insert(_entry(toolId, form));
    _changed();
  }

  /// Saves these inputs. False when the saved list is full.
  bool save(String toolId, Map<String, Object?> form, {String? name}) {
    if (savedMatch(toolId, form) != null) return true;
    if (saved.length >= maxSaved) return false;
    final identity = _identity(toolId, form);
    if (identity == null) return false;
    _entries.removeWhere((e) => !e.saved && _same(e, toolId, identity));
    _insert(_entry(toolId, form, saved: true, name: name));
    _changed();
    return true;
  }

  /// Saves an existing recent. False when the saved list is full.
  bool saveEntry(String id, {String? name}) {
    final i = _entries.indexWhere((e) => e.id == id);
    if (i < 0) return false;
    final e = _entries[i];
    if (savedMatch(e.toolId, e.form) != null) return true;
    if (saved.length >= maxSaved) return false;
    _entries[i] = _copy(e, saved: true, name: name);
    _changed();
    return true;
  }

  void unsave(String id) => _replace(id, (e) => _copy(e, saved: false));

  void rename(String id, String? name) =>
      _replace(id, (e) => _copy(e, saved: e.saved, name: name));

  void _replace(String id, HistoryEntry Function(HistoryEntry) change) {
    final i = _entries.indexWhere((e) => e.id == id);
    if (i < 0) return;
    _entries[i] = change(_entries[i]);
    _trim();
    _changed();
  }

  void delete(String id) {
    _entries.removeWhere((e) => e.id == id);
    _changed();
  }

  /// Puts back a deleted entry.
  void restore(HistoryEntry entry) {
    if (_entries.any((e) => e.id == entry.id)) return;
    _insert(entry);
    _trim();
    _changed();
  }

  void clearRecent() {
    _entries.removeWhere((e) => !e.saved);
    _changed();
  }

  Future<void> clearAll() async {
    _entries.clear();
    notifyListeners();
    await _store.remove(storageKey);
  }

  HistoryEntry _entry(
    String toolId,
    Map<String, Object?> form, {
    bool saved = false,
    String? name,
  }) {
    final at = _now().toUtc();
    return HistoryEntry(
      id: '${at.microsecondsSinceEpoch}-${_sequence++}',
      toolId: toolId,
      createdAt: at,
      form: form,
      saved: saved,
      name: saved ? HistoryEntry.cleanName(name) : null,
    );
  }

  HistoryEntry _copy(HistoryEntry e, {required bool saved, String? name}) =>
      HistoryEntry(
        id: e.id,
        toolId: e.toolId,
        createdAt: e.createdAt,
        form: e.form,
        saved: saved,
        name: saved ? HistoryEntry.cleanName(name) : null,
      );

  void _insert(HistoryEntry entry) {
    final i = _entries.indexWhere((e) => !e.createdAt.isAfter(entry.createdAt));
    _entries.insert(i < 0 ? _entries.length : i, entry);
  }

  /// Drops the oldest recents past [maxRecent].
  void _trim() {
    var count = 0;
    _entries.removeWhere((e) => !e.saved && ++count > maxRecent);
  }

  void _changed() {
    _trim();
    notifyListeners();
    _store.write(
      storageKey,
      jsonEncode([for (final e in _entries) e.toJson()]),
    );
  }
}
