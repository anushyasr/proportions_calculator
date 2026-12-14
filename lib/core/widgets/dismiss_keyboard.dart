import 'package:flutter/widgets.dart';

/// Takes focus off any text field. Call before opening a sheet, dialog, menu
/// or the system share sheet: otherwise closing it gives the field focus back
/// and the keyboard covers the result.
void dismissKeyboard() => FocusManager.instance.primaryFocus?.unfocus();
