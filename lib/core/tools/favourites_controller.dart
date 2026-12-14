import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'tool_registry.dart';

/// The user's favourite tool ids, in the order they were added. Persisted.
class FavouritesController extends ChangeNotifier {
  FavouritesController._(this._prefs, this._known, List<String> ids)
    : _ids = ids;

  static const storageKey = 'favourites.v1';

  final SharedPreferences _prefs;
  final Set<String> _known;
  List<String> _ids;

  /// Loads the saved list. Ids that are not in [knownIds] (a tool that was
  /// removed) and duplicates are dropped.
  static Future<FavouritesController> load({Set<String>? knownIds}) async {
    final prefs = await SharedPreferences.getInstance();
    final known = knownIds ?? {for (final t in toolRegistry) t.id};
    final seen = <String>{};
    final ids = [
      for (final id in prefs.getStringList(storageKey) ?? const <String>[])
        if (known.contains(id) && seen.add(id)) id,
    ];
    return FavouritesController._(prefs, known, ids);
  }

  List<String> get ids => List.unmodifiable(_ids);
  bool isFavourite(String id) => _ids.contains(id);

  Future<void> clear() async {
    _ids = [];
    notifyListeners();
    await _prefs.remove(storageKey);
  }

  Future<void> toggle(String id) async {
    if (!_known.contains(id)) return;
    _ids = isFavourite(id) ? ([..._ids]..remove(id)) : [..._ids, id];
    notifyListeners();
    await _prefs.setStringList(storageKey, _ids);
  }
}

/// Provides [FavouritesController] to the tree.
class FavouritesScope extends InheritedNotifier<FavouritesController> {
  const FavouritesScope({
    required FavouritesController controller,
    required super.child,
    super.key,
  }) : super(notifier: controller);

  static FavouritesController of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<FavouritesScope>();
    assert(scope != null, 'No FavouritesScope above this context');
    return scope!.notifier!;
  }
}

extension FavouritesContext on BuildContext {
  /// The favourites (registers a dependency).
  FavouritesController get favourites => FavouritesScope.of(this);
}
