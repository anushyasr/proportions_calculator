import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../format/number_codec.dart';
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
    this.helperText,
    this.errorText,
    this.hintText,
    this.textInputAction = TextInputAction.next,
    this.focusNode,
    this.enabled = true,
    this.autofocus = false,
  });

  final String label;

  /// Optional external controller. Its text is kept formatted by the field.
  final TextEditingController? controller;

  /// Value shown initially (only when no controller text is set).
  final double? initialValue;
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
  final String? helperText;

  /// Error from the caller; wins over the min / max messages.
  final String? errorText;
  final String? hintText;

  /// `next` moves to the next field; use `done` for the last one.
  final TextInputAction textInputAction;
  final FocusNode? focusNode;
  final bool enabled;
  final bool autofocus;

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
    if (prev == null) {
      if (text.isEmpty && widget.initialValue != null) {
        _controller.text = next.formatValue(widget.initialValue);
      } else if (text.isNotEmpty) {
        _controller.text = next.formatValue(next.parse(text));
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
    _value = _codec!.parse(_controller.text);
  }

  void _onText() {
    final v = _codec!.parse(_controller.text);
    final changed = v != _value;
    _value = v;
    if (_pasteRejected && changed) _pasteRejected = false;
    if (changed) widget.onChanged?.call(v);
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
      onSubmitted: (_) => widget.onSubmitted?.call(_value),
      style: Theme.of(context).textTheme.bodyLarge,
      decoration: InputDecoration(
        labelText: widget.label,
        hintText: widget.hintText,
        helperText: widget.helperText,
        errorText: _error(l10n),
        errorMaxLines: 2,
        prefixText: widget.prefix,
        suffixText: widget.suffix,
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
