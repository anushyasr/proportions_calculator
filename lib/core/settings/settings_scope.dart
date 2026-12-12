import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';

import '../format/app_number_format.dart';
import 'settings_controller.dart';

/// Provides [SettingsController] and the derived [AppNumberFormat] to the
/// tree. Rebuilds dependents when settings or the device locale change.
class SettingsScope extends StatefulWidget {
  const SettingsScope({
    required this.controller,
    required this.child,
    super.key,
  });

  final SettingsController controller;
  final Widget child;

  /// The controller; registers a dependency (rebuilds on change).
  static SettingsController of(BuildContext context) {
    final scope = context
        .dependOnInheritedWidgetOfExactType<_SettingsInherited>();
    assert(scope != null, 'No SettingsScope above this context');
    return scope!.controller;
  }

  @override
  State<SettingsScope> createState() => _SettingsScopeState();
}

class _SettingsScopeState extends State<SettingsScope>
    with WidgetsBindingObserver {
  int _revision = 0;

  @override
  void initState() {
    super.initState();
    widget.controller.addListener(_changed);
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didUpdateWidget(SettingsScope old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      old.controller.removeListener(_changed);
      widget.controller.addListener(_changed);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    widget.controller.removeListener(_changed);
    super.dispose();
  }

  @override
  void didChangeLocales(List<Locale>? locales) => _changed();

  void _changed() {
    if (mounted) setState(() => _revision++);
  }

  @override
  Widget build(BuildContext context) => _SettingsInherited(
    controller: widget.controller,
    revision: _revision,
    format: widget.controller.numberFormatFor(_deviceTag()),
    child: widget.child,
  );
}

String _deviceTag() => PlatformDispatcher.instance.locale.toLanguageTag();

class _SettingsInherited extends InheritedWidget {
  const _SettingsInherited({
    required this.controller,
    required this.revision,
    required this.format,
    required super.child,
  });

  final SettingsController controller;
  final int revision;
  final AppNumberFormat format;

  @override
  bool updateShouldNotify(_SettingsInherited old) =>
      old.revision != revision || old.controller != controller;
}

/// Forces a number format for a subtree (component gallery, previews).
class NumberFormatOverride extends InheritedWidget {
  const NumberFormatOverride({
    required this.format,
    required super.child,
    super.key,
  });

  final AppNumberFormat format;

  @override
  bool updateShouldNotify(NumberFormatOverride old) => old.format != format;
}

extension SettingsContext on BuildContext {
  /// The active number format. Without a [SettingsScope] (e.g. in a widget
  /// test) it falls back to defaults for the device locale.
  AppNumberFormat get numberFormat {
    final forced = dependOnInheritedWidgetOfExactType<NumberFormatOverride>();
    if (forced != null) return forced.format;
    final scope = dependOnInheritedWidgetOfExactType<_SettingsInherited>();
    return scope?.format ?? AppNumberFormat.resolve(deviceLocale: _deviceTag());
  }

  /// The settings controller (registers a dependency).
  SettingsController get settings => SettingsScope.of(this);
}
