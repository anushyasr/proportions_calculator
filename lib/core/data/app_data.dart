import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';

import '../settings/settings_controller.dart';
import 'history_controller.dart';
import 'key_value_store.dart';
import 'tool_sessions.dart';

typedef ShareText = Future<void> Function(String text);

Future<void> _systemShare(String text) async {
  await SharePlus.instance.share(ShareParams(text: text));
}

/// Everything the user stores, and the way out of the app (share).
class AppData {
  AppData({
    required KeyValueStore store,
    required SettingsController settings,
    DateTime Function()? now,
    ShareText? share,
  }) : this._(DebouncedStore(store), settings, now, share ?? _systemShare);

  AppData._(
    this.store,
    SettingsController settings,
    DateTime Function()? now,
    this.share,
  ) : history = HistoryController(store, now: now) {
    sessions = ToolSessions(store, settings, history);
  }

  final DebouncedStore store;
  final HistoryController history;
  late final ToolSessions sessions;
  final ShareText share;

  /// The app is going to the background.
  Future<void> pause() {
    final active = sessions.activeToolId;
    if (active != null) sessions.record(active);
    return store.flush();
  }

  Future<void> dispose() {
    sessions.dispose();
    return store.flush();
  }
}

class AppDataScope extends InheritedWidget {
  const AppDataScope({required this.data, required super.child, super.key});

  final AppData data;

  static AppData? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AppDataScope>()?.data;

  static AppData of(BuildContext context) => maybeOf(context)!;

  @override
  bool updateShouldNotify(AppDataScope old) => old.data != data;
}
