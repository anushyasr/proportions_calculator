import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Locale;

import 'package:flutter/foundation.dart';

import '../../l10n/app_localizations.dart';
import '../format/app_number_format.dart';
import '../settings/settings_controller.dart';
import '../tools/tool_form.dart';
import '../tools/tool_registry.dart';
import 'history_controller.dart';
import 'key_value_store.dart';

/// The form of each tool, alive for the whole session, remembered across
/// restarts (`form.<toolId>.v1`) and recorded in the history.
///
/// Notifies when a form is *replaced*; changes inside a form notify the form.
class ToolSessions extends ChangeNotifier {
  ToolSessions(this._store, this._settings, this._history)
    : _remember = _settings.rememberInputs {
    _settings.addListener(_settingsChanged);
  }

  static const int schema = 1;
  static String storageKey(String toolId) => 'form.$toolId.v1';

  final KeyValueStore _store;
  final SettingsController _settings;
  final HistoryController _history;
  final Map<String, ToolForm> _forms = {};
  final Map<String, VoidCallback> _listeners = {};
  bool _remember;

  /// The tool on screen, recorded when the app goes to the background.
  String? activeToolId;

  ToolForm formFor(String toolId) {
    final existing = _forms[toolId];
    if (existing != null) return existing;
    final tool = toolById(toolId)!;
    ToolForm? form;
    if (_settings.rememberInputs) {
      final raw = _store.read(storageKey(toolId));
      if (raw != null) {
        try {
          final json = jsonDecode(raw);
          if (json is Map && (json['schema'] ?? schema) == schema) {
            form = tool.createForm(json);
          }
        } catch (e) {
          debugPrint('Ignoring stored inputs of "$toolId": $e');
        }
      }
    }
    return _attach(toolId, form ?? tool.createForm());
  }

  /// Shows [form] in the tool, e.g. one opened from the history.
  void replaceForm(String toolId, ToolForm form) {
    _detach(toolId);
    _attach(toolId, form);
    _persist(toolId);
    notifyListeners();
  }

  ToolForm _attach(String toolId, ToolForm form) {
    void changed() => _persist(toolId);
    form.addListener(changed);
    _listeners[toolId] = changed;
    return _forms[toolId] = form;
  }

  void _detach(String toolId) {
    final listener = _listeners.remove(toolId);
    if (listener != null) _forms.remove(toolId)?.removeListener(listener);
  }

  void _persist(String toolId) {
    final form = _forms[toolId];
    if (form == null || !_settings.rememberInputs) return;
    if (form.isDefault) {
      _store.remove(storageKey(toolId));
    } else {
      _store.write(
        storageKey(toolId),
        jsonEncode({'schema': schema, ...form.toJson()}),
      );
    }
  }

  void _settingsChanged() {
    if (_settings.rememberInputs == _remember) return;
    _remember = _settings.rememberInputs;
    if (_remember) {
      _forms.keys.forEach(_persist);
    } else {
      _removeStored();
    }
  }

  void _removeStored() {
    for (final t in toolRegistry) {
      _store.remove(storageKey(t.id));
    }
  }

  static final _checkStrings = lookupAppLocalizations(const Locale('en'));
  static final _checkFormat = AppNumberFormat.resolve(deviceLocale: 'en-US');

  /// Records the tool's inputs as a recent, if they give a result and history
  /// is on. The inputs are read now; with [defer] they are added in a
  /// microtask, so listeners are not notified while the tree is changing.
  void record(String toolId, {bool defer = false}) {
    final form = _forms[toolId];
    if (form == null || !_settings.keepHistory) return;
    final valid =
        toolById(toolId)!.summarise(form, _checkStrings, _checkFormat) != null;
    if (!valid) return;
    final json = form.toJson();
    if (!defer) return _history.record(toolId, json);
    scheduleMicrotask(() {
      if (!_disposed) _history.record(toolId, json);
    });
  }

  /// Forgets every input, stored and in memory.
  void clearAll() {
    _forms.keys.toList().forEach(_detach);
    _removeStored();
    notifyListeners();
  }

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _settings.removeListener(_settingsChanged);
    _forms.keys.toList().forEach(_detach);
    super.dispose();
  }
}
