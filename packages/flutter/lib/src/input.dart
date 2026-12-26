import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'form.dart';
import 'form_item.dart';

enum PInputType { text, password, email, search, url, tel }

class PInput extends StatefulWidget {
  const PInput({
    super.key,
    this.value,
    this.initialValue = '',
    this.onChanged,
    this.onSubmitted,
    this.type = PInputType.text,
    this.size = PSize.md,
    this.disabled = false,
    this.readOnly = false,
    this.invalid = false,
    this.placeholder,
    this.label,
    this.prefix,
    this.suffix,
    this.focusNode,
    this.maxLength,
    this.autofillHints,
    this.rows = 1,
    this.maxRows = 1,
    this.numeric,
  });
  final String? value, placeholder, label;
  final String initialValue;
  final ValueChanged<String>? onChanged, onSubmitted;
  final PInputType type;
  final PSize size;
  final bool disabled, readOnly, invalid;
  final Widget? prefix, suffix;
  final FocusNode? focusNode;
  final int? maxLength, maxRows;
  final int rows;
  final Iterable<String>? autofillHints;
  final ({double? min, double? max, double step})? numeric;
  @override
  State<PInput> createState() => _InputState();
}

class _InputState extends State<PInput>
    implements PFieldControl, LocalizedField {
  late final _initial = widget.value ?? widget.initialValue;
  late final _controller = TextEditingController(text: _initial);
  final _ownFocus = FocusNode();
  FocusNode get _node => widget.focusNode ?? _ownFocus;
  PFormItemState? _item;
  PFormState? _form;
  bool _hover = false;
  bool _composing = false;
  late String _reported = _initial;
  @override
  String get value => _controller.text;
  @override
  bool get disabled => widget.disabled;
  @override
  void focus() {
    if (!disabled) _node.requestFocus();
  }

  @override
  void reset() {
    if (widget.value == null) _replace(_initial);
    widget.onChanged?.call(_initial);
  }

  double? get _number {
    final n = double.tryParse(value);
    return n != null && n.isFinite ? n : null;
  }

  @override
  String? get validationError =>
      validationMessage?.call(PuniyuLocalizations.of(context));

  @override
  FieldMessage? get validationMessage {
    if (_composing) return (l) => l.t('input.compose');
    if (value.isEmpty || widget.readOnly) return null;
    if (widget.numeric case final config?) {
      final n = _number;
      if (n == null) return (l) => l.t('input.number');
      if (n < (config.min ?? double.negativeInfinity))
        return (l) => l.t('input.min', {'min': config.min});
      if (n > (config.max ?? double.infinity))
        return (l) => l.t('input.max', {'max': config.max});
      final steps = (n - (config.min ?? 0)) / config.step;
      if ((steps - steps.roundToDouble()).abs() > 1e-8)
        return (l) => l.t('input.step', {'step': config.step});
    }
    if (widget.type == PInputType.email &&
        !RegExp(r'^[^\s@]+@[^\s@]+$').hasMatch(value))
      return (l) => l.t('input.email');
    if (widget.type == PInputType.url && Uri.tryParse(value)?.hasScheme != true)
      return (l) => l.t('input.url');
    return null;
  }

  @override
  void initState() {
    super.initState();
    _node.addListener(_focusChanged);
    _controller.addListener(_edited);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _form = PForm.maybeOf(context);
    final item = PFormItem.maybeOf(context);
    if (_item != item) {
      _item?.detach(this);
      _item = item;
      item?.attach(this);
    }
  }

  @override
  void didUpdateWidget(PInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusNode != oldWidget.focusNode) {
      (oldWidget.focusNode ?? _ownFocus).removeListener(_focusChanged);
      _node.addListener(_focusChanged);
    }
    if (widget.readOnly != oldWidget.readOnly ||
        widget.disabled != oldWidget.disabled ||
        widget.numeric != oldWidget.numeric ||
        widget.type != oldWidget.type) {
      _item?.invalidate();
    }
    if (widget.value case final next?) {
      if (next != value &&
          (!_composing || next != oldWidget.value) &&
          !(widget.numeric != null &&
              _node.hasFocus &&
              double.tryParse(next) == _number)) {
        _replace(next);
        _item?.invalidate();
      }
    }
  }

  @override
  void dispose() {
    _item?.detach(this);
    _node.removeListener(_focusChanged);
    _ownFocus.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _replace(String next) {
    _reported = next;
    _composing = false;
    _controller.value = TextEditingValue(
      text: next,
      selection: TextSelection.collapsed(offset: next.length),
    );
  }

  void _edited() {
    if (!_controller.value.composing.isCollapsed) {
      if (!_composing) _item?.clearValidate();
      _composing = true;
      return;
    }
    _composing = false;
    if (value == _reported) return;
    _reported = value;
    widget.onChanged?.call(value);
    _item?.changed();
    if (widget.value != null) {
      WidgetsBinding.instance.ensureVisualUpdate();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || _composing) return;
        final next = widget.value;
        if (next != null &&
            next != value &&
            (widget.numeric == null || double.tryParse(next) != _number)) {
          _replace(next);
          _item?.changed();
        }
      });
    }
  }

  void _focusChanged() {
    setState(() {});
    if (!_node.hasFocus && !_composing && !disabled) {
      _commit();
      _item?.validate();
    }
  }

  void _commit([int? direction]) {
    final config = widget.numeric;
    if (config == null || widget.readOnly || disabled || _composing) return;
    var n = _number;
    if (n == null && direction == null) return;
    final base = config.min ?? 0;
    if (direction != null) {
      final steps = ((n ?? 0) - base) / config.step;
      n =
          base +
          (direction > 0
                  ? (steps + 1e-10).floor() + 1
                  : (steps - 1e-10).ceil() - 1) *
              config.step;
      if (config.max case final max? when n > max) {
        final last = ((max - base) / config.step + 1e-10).floor();
        n = base + last * config.step;
      }
      n = double.parse(n.toStringAsPrecision(14));
    }
    n = n!
        .clamp(
          config.min ?? double.negativeInfinity,
          config.max ?? double.infinity,
        )
        .toDouble();
    if (n != _number || direction != null) {
      final text = n.toString().replaceFirst(RegExp(r'\.0$'), '');
      _controller.value = TextEditingValue(
        text: text,
        selection: TextSelection.collapsed(offset: text.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final item = _item;
    final invalid = widget.invalid || item?.error != null;
    final multi = widget.maxRows != 1;
    final number = widget.numeric != null;
    final color = disabled ? c.disabledForeground : c.foreground;
    final style = Sakura.textStyle(
      context,
      size: SakuraTypography.body.size,
      height: SakuraTypography.body.height,
    ).copyWith(color: color);
    final radius = BorderRadius.circular(SakuraRadius.md);
    final field = TextField(
      controller: _controller,
      focusNode: _node,
      enabled: !disabled,
      readOnly: widget.readOnly,
      style: style,
      cursorColor: c.focus,
      obscureText: widget.type == PInputType.password,
      enableSuggestions: widget.type != PInputType.password,
      autocorrect: widget.type == PInputType.text,
      keyboardType: multi
          ? TextInputType.multiline
          : number
          ? const TextInputType.numberWithOptions(decimal: true, signed: true)
          : switch (widget.type) {
              PInputType.email => TextInputType.emailAddress,
              PInputType.tel => TextInputType.phone,
              PInputType.url => TextInputType.url,
              PInputType.password => TextInputType.visiblePassword,
              _ => TextInputType.text,
            },
      inputFormatters: number
          ? [
              TextInputFormatter.withFunction((oldValue, newValue) {
                if (!newValue.composing.isCollapsed ||
                    RegExp(
                      r'^[+-]?(?:[0-9]+\.?[0-9]*|\.[0-9]*)?(?:[eE][+-]?[0-9]*)?$',
                    ).hasMatch(newValue.text))
                  return newValue;
                return oldValue.composing.isCollapsed
                    ? oldValue
                    : TextEditingValue(text: _reported);
              }),
            ]
          : null,
      autofillHints: widget.autofillHints,
      textInputAction: multi
          ? TextInputAction.newline
          : widget.type == PInputType.search
          ? TextInputAction.search
          : TextInputAction.done,
      minLines: widget.rows,
      maxLines: widget.maxRows,
      maxLength: widget.maxLength,
      maxLengthEnforcement: MaxLengthEnforcement.truncateAfterCompositionEnds,
      onEditingComplete: () {
        if (!number &&
            !multi &&
            _form == null &&
            widget.onSubmitted == null &&
            !_composing) {
          _node.unfocus();
        }
      },
      onSubmitted: multi
          ? null
          : (_) {
              if (_composing || disabled || widget.readOnly) return;
              _commit();
              widget.onSubmitted?.call(value);
              if (widget.onSubmitted == null) _form?.submit();
            },
      decoration: InputDecoration.collapsed(
        hintText: widget.placeholder,
        hintStyle: style.copyWith(
          color: disabled ? color : c.foregroundSecondary,
        ),
      ).copyWith(counterText: ''),
    );
    return Semantics(
      label: widget.label ?? item?.widget.label,
      hint: item?.description,
      isRequired: item?.widget.required,
      validationResult: invalid
          ? SemanticsValidationResult.invalid
          : SemanticsValidationResult.none,
      child: Focus(
        canRequestFocus: false,
        onKeyEvent: (_, event) {
          if (!number ||
              _composing ||
              disabled ||
              widget.readOnly ||
              event is KeyUpEvent)
            return KeyEventResult.ignored;
          final key = event.logicalKey;
          if (key != LogicalKeyboardKey.arrowUp &&
              key != LogicalKeyboardKey.arrowDown)
            return KeyEventResult.ignored;
          _commit(key == LogicalKeyboardKey.arrowUp ? 1 : -1);
          return KeyEventResult.handled;
        },
        child: GestureDetector(
          behavior: HitTestBehavior.translucent,
          excludeFromSemantics: true,
          onTap: disabled ? null : focus,
          child: MouseRegion(
            onEnter: (_) => setState(() => _hover = true),
            onExit: (_) => setState(() => _hover = false),
            child: Container(
              constraints: BoxConstraints(
                minHeight: widget.size.heightOf(context),
              ),
              padding: EdgeInsets.symmetric(
                horizontal: 11,
                vertical: multi ? (widget.size.height - 20) / 2 : 0,
              ),
              decoration: BoxDecoration(
                color: disabled ? c.disabledBackground : c.surface,
                borderRadius: radius,
                border: Border.all(
                  color: disabled
                      ? c.borderControl
                      : invalid
                      ? c.dangerForeground
                      : _hover && !widget.readOnly
                      ? c.foregroundSecondary
                      : c.borderControl,
                ),
                boxShadow: _node.hasFocus && !disabled
                    ? [
                        BoxShadow(color: c.focus, spreadRadius: 4),
                        BoxShadow(color: c.surface, spreadRadius: 2),
                      ]
                    : null,
              ),
              child: IconTheme(
                data: IconThemeData(
                  size: widget.size.iconSize,
                  color: disabled ? color : c.foregroundSecondary,
                ),
                child: Row(
                  spacing: SakuraSpacing.sm,
                  children: [
                    if (widget.prefix case final prefix?) prefix,
                    Expanded(child: field),
                    if (widget.suffix case final suffix?) suffix,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
