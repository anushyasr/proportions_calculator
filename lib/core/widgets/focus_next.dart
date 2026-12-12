import 'package:material_ui/material_ui.dart';

/// The keyboard's "next": moves to the next text field below or beside the
/// focused one, skipping buttons and toggles in between (landing on one would
/// close the keyboard). With no text field after it, the keyboard closes.
///
/// Use as `onEditingComplete` of a field whose `textInputAction` is `next`.
void focusNextTextField() {
  final current = FocusManager.instance.primaryFocus;
  if (current == null) return;
  final all = current.nearestScope?.traversalDescendants;
  if (all == null) return;
  final fields = <FocusNode>[
    for (final node in all)
      if (node.context != null && _isTextField(node)) node,
  ]..sort(_readingOrder);
  final i = fields.indexOf(current);
  if (i >= 0 && i + 1 < fields.length) {
    fields[i + 1].requestFocus();
  } else {
    current.unfocus();
  }
}

bool _isTextField(FocusNode node) =>
    node.context?.findAncestorWidgetOfExactType<EditableText>() != null;

/// Top to bottom, then left to right (fields of one row share a top).
int _readingOrder(FocusNode a, FocusNode b) {
  final byTop = a.rect.top.round().compareTo(b.rect.top.round());
  return byTop != 0 ? byTop : a.rect.left.compareTo(b.rect.left);
}
