import 'package:flutter/foundation.dart';

/// Every input of one tool. It notifies when an input changes.
abstract class ToolForm extends ChangeNotifier {
  Map<String, Object?> toJson();

  /// True when nothing differs from a fresh form.
  bool get isDefault;

  void reset();

  /// What makes two calculations the same: the inputs, without view state.
  Map<String, Object?> get identity => toJson();
}

/// Equality of two JSON values (maps, lists, numbers, strings, bools).
bool jsonEquals(Object? a, Object? b) {
  if (a is Map && b is Map) {
    return a.length == b.length &&
        a.keys.every((k) => b.containsKey(k) && jsonEquals(a[k], b[k]));
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!jsonEquals(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}
