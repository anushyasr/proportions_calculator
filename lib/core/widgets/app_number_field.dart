import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../format/number_codec.dart';
import 'focus_next.dart';
import '../settings/settings_scope.dart';
import '../theme/app_spacing.dart';

/// Locale-aware number input. Groups digits as you type, understands the
/// decimal key of the keyboard and exposes the parsed [double] (empty → null).
class AppNumberField extends StatefulWidget {
  const AppNumberField({
    required this.label,
    super.key,
    this.controller,
    this.initialValue,
    this.onChanged,
    this.onSubmitted,
    this.allowNegative = false,
    this.maxDecimals = 2,
    this.min,
    this.max,
    this.prefix,
    this.suffix,
    this.currency = false,
    this.helperText,
    this.errorText,
    this.hintText,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
    this.enabled = true,
    this.autofocus = false,
    this.highlighted = false,
  });

  final String label;

  /// Optional external controller. Its text is kept formatted by the field.
  final TextEditingController? controller;

  /// Value shown initially (only when no controller text is set).
  ///
  /// [onChanged] is not called while building. Instead, the field reports a
  /// value it set itself (initial text, or a re-render that changed the
  /// value) once, right after the frame, so a parent that starts with `null`
  /// ends up with the right value.
  final double? initialValue;

  /// Called when the value changes. Never called synchronously during build.
  final ValueChanged<double?>? onChanged;
  final ValueChanged<double?>? onSubmitted;
  final bool allowNegative;
  final int maxDecimals;

  /// Validation limits: show a message but never block typing.
  final double? min;
  final double? max;

  /// Text before / after the number (`$`, `%`, `×`, `yrs`).
  final String? prefix;
  final String? suffix;

  /// Adds the currency symbol on the side the number format puts it (`$1`
  /// or `1 €`). An explicit [prefix] / [suffix] wins on its side.
  final bool currency;
  final String? helperText;

  /// Error from the caller; wins over the min / max messages.
  final String? errorText;
  final String? hintText;

  /// `next` moves to the next field; use `done` for the last one.
  final TextInputAction textInputAction;
  final FocusNode? focusNode;
  final bool enabled;
  final bool autofocus;

  /// Shows the field as a computed answer: tinted fill, and the [hintText]
  /// stays visible under a raised label while the field is empty.
  final bool highlighted;

  @override
  State<AppNumberField> createState() => _AppNumberFieldState();
}

class _AppNumberFieldState extends State<AppNumberField> {
  TextEditingController? _own;
  TextEditingController get _controller =>
      widget.controller ?? (_own ??= TextEditingController());

  NumberCodec? _codec;
  late TextInputFormatter _formatter;
  double? _value;

  /// The last value the parent was told about (or `null` before the first).
  double? _announced;
  bool _announceQueued = false;

  /// True while the field itself writes the controller (no `onChanged`).
  bool _writing = false;
  bool _pasteRejected = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _applyCodec(
      context.numberFormat.codec.copyWith(
        allowNegative: widget.allowNegative,
        maxDecimals: widget.maxDecimals,
      ),
    );
  }

  @override
  void didUpdateWidget(AppNumberField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_onText);
      _controller.addListener(_onText);
    }
    if (old.allowNegative != widget.allowNegative ||
        old.maxDecimals != widget.maxDecimals) {
      _applyCodec(
        _codec!.copyWith(
          allowNegative: widget.allowNegative,
          maxDecimals: widget.maxDecimals,
        ),
      );
    }
  }

  /// Installs [next]; when the style changed, re-renders the current value.
  void _applyCodec(NumberCodec next) {
    final prev = _codec;
    _codec = next;
    _formatter = _CodecFormatter(
      () => _codec!,
      onRejected: () => setState(() => _pasteRejected = true),
    );
    final text = _controller.text;
    _writing = true;
    try {
      if (prev == null) {
        if (text.isEmpty && widget.initialValue != null) {
          _controller.text = next.formatValue(widget.initialValue);
        } else if (text.isNotEmpty) {
          final rendered = next.formatValue(next.parse(text));
          if (rendered != text) _controller.text = rendered;
        }
      } else if (text.isNotEmpty) {
        final v = prev.parse(text);
        final rendered = next.formatValue(v);
        if (rendered != text) {
          _controller.value = TextEditingValue(
            text: rendered,
            selection: TextSelection.collapsed(offset: rendered.length),
          );
        }
      }
    } finally {
      _writing = false;
    }
    _value = _codec!.parse(_controller.text);
    if (_value != _announced) _announceAfterFrame();
  }

  /// Tells the parent about a value the field set itself, after the frame.
  void _announceAfterFrame() {
    if (_announceQueued) return;
    _announceQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _announceQueued = false;
      if (!mounted || _value == _announced) return;
      _announced = _value;
      widget.onChanged?.call(_value);
    });
  }

  void _onText() {
    if (_writing) return; // initial / re-rendered text: build follows anyway
    final v = _codec!.parse(_controller.text);
    final changed = v != _value;
    _value = v;
    if (_pasteRejected && changed) _pasteRejected = false;
    if (changed) {
      _announced = v;
      widget.onChanged?.call(v);
    }
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    (widget.controller ?? _own)?.removeListener(_onText);
    _own?.dispose();
    super.dispose();
  }

  String? _error(AppLocalizations l10n) {
    if (widget.errorText != null) return widget.errorText;
    if (_pasteRejected) return l10n.errorNotNumber;
    final v = _value;
    final f = context.numberFormat;
    if (v != null && widget.min != null && v < widget.min!) {
      return l10n.errorMin(f.plain(widget.min!, maxDecimals: 10));
    }
    if (v != null && widget.max != null && v > widget.max!) {
      return l10n.errorMax(f.plain(widget.max!, maxDecimals: 10));
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    final hasText = _controller.text.isNotEmpty;
    final fmt = context.numberFormat;
    return TextField(
      controller: _controller,
      focusNode: widget.focusNode,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      keyboardType: TextInputType.numberWithOptions(
        decimal: widget.maxDecimals > 0,
        signed: widget.allowNegative,
      ),
      textInputAction: widget.textInputAction,
      inputFormatters: [_formatter],
      onEditingComplete: widget.textInputAction == TextInputAction.next
          ? focusNextTextField
          : null,
      onSubmitted: (_) => widget.onSubmitted?.call(_value),
      style: Theme.of(context).textTheme.titleMedium,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hintText,
        hintStyle: widget.highlighted
            ? Theme.of(context).textTheme.titleMedium
                  ?.copyWith(color: scheme.onPrimaryContainer)
            : null,
        floatingLabelBehavior: widget.highlighted
            ? FloatingLabelBehavior.always
            : null,
        fillColor: widget.highlighted ? scheme.primaryContainer : null,
        helperText: widget.helperText,
        errorText: _error(l10n),
        helperMaxLines: 4,
        errorMaxLines: 4,
        prefixText:
            widget.prefix ?? (widget.currency ? fmt.currencyPrefix : null),
        suffixText:
            widget.suffix ?? (widget.currency ? fmt.currencySuffix : null),
        suffixIcon: hasText && widget.enabled
            ? IconButton(
                tooltip: l10n.actionClear,
                icon: Icon(Icons.cancel, color: scheme.onSurfaceVariant),
                onPressed: () {
                  _controller.clear();
                },
              )
            : null,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: Gap.l,
          vertical: Gap.m,
        ),
      ),
    );
  }
}

class _CodecFormatter extends TextInputFormatter {
  _CodecFormatter(this._codec, {required this.onRejected});
  final NumberCodec Function() _codec;
  final VoidCallback onRejected;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (oldValue.text == newValue.text) return newValue;
    final caret = newValue.selection.isValid
        ? newValue.selection.extentOffset
        : newValue.text.length;
    final r = _codec().edit(
      oldText: oldValue.text,
      newText: newValue.text,
      newCaret: caret,
    );
    if (r.rejected) {
      WidgetsBinding.instance.addPostFrameCallback((_) => onRejected());
      return oldValue;
    }
    return TextEditingValue(
      text: r.text,
      selection: TextSelection.collapsed(offset: r.caret),
    );
  }
}
