import 'dart:ui' show SemanticsValidationResult;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'form_item.dart';

class PSlider extends StatefulWidget {
  const PSlider({
    super.key,
    required this.value,
    this.onChanged,
    this.size = PSize.md,
    this.disabled = false,
    this.label,
    this.focusNode,
    this.min = 0,
    this.max = 100,
    this.step = 1,
  }) : assert(step > 0),
       assert(min <= max);
  final double value, min, max, step;
  final ValueChanged<double>? onChanged;
  final PSize size;
  final bool disabled;
  final String? label;
  final FocusNode? focusNode;
  @override
  State<PSlider> createState() => _SliderState();
}

class _SliderState extends State<PSlider> implements PFieldControl {
  final _ownFocus = FocusNode();
  FocusNode get _node => widget.focusNode ?? _ownFocus;
  PFormItemState? _item;
  bool _focused = false;
  late final double _initial;
  int get _steps => ((widget.max - widget.min) / widget.step + 1e-10).floor();
  double _snap(double v) {
    final i = ((v - widget.min) / widget.step).round().clamp(0, _steps);
    return double.parse((widget.min + i * widget.step).toStringAsPrecision(14))
        .clamp(widget.min, widget.max)
        .toDouble();
  }

  double get _current => _snap(widget.value);
  @override
  String get value => _current.toString().replaceFirst(RegExp(r'\.0$'), '');
  @override
  bool get disabled =>
      widget.disabled || widget.onChanged == null || _steps == 0;
  @override
  String? get validationError => null;
  @override
  void focus() {
    if (!disabled) _node.requestFocus();
  }

  @override
  void reset() => widget.onChanged?.call(_initial);
  @override
  void initState() {
    super.initState();
    _initial = _snap(widget.value);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final item = PFormItem.maybeOf(context);
    if (item != _item) {
      _item?.detach(this);
      _item = item;
      item?.attach(this);
    }
  }

  @override
  void didUpdateWidget(PSlider oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value ||
        oldWidget.disabled != widget.disabled ||
        oldWidget.min != widget.min ||
        oldWidget.max != widget.max ||
        oldWidget.step != widget.step) {
      _item?.invalidate();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _item?.validate();
      });
    }
  }

  @override
  void dispose() {
    _item?.detach(this);
    _ownFocus.dispose();
    super.dispose();
  }

  void _change(double v) {
    final next = _snap(v);
    if (next != _current && !disabled) widget.onChanged?.call(next);
  }

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    return Semantics(
      isRequired: _item?.widget.required,
      validationResult: _item?.error == null
          ? SemanticsValidationResult.none
          : SemanticsValidationResult.invalid,
      label: widget.label ?? _item?.widget.label,
      hint: _item?.description,
      child: Focus(
        canRequestFocus: false,
        onFocusChange: (focused) {
          setState(() => _focused = focused);
          if (!focused) _item?.validate();
        },
        onKeyEvent: (_, event) {
          if (disabled || event is KeyUpEvent) return KeyEventResult.ignored;
          final next = switch (event.logicalKey) {
            LogicalKeyboardKey.home => widget.min,
            LogicalKeyboardKey.end => widget.max,
            LogicalKeyboardKey.pageUp => _current + 10 * widget.step,
            LogicalKeyboardKey.pageDown => _current - 10 * widget.step,
            _ => null,
          };
          if (next == null) return KeyEventResult.ignored;
          _change(next);
          return KeyEventResult.handled;
        },
        child: Container(
          decoration: _focused && !disabled
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(SakuraRadius.md),
                  boxShadow: [
                    BoxShadow(color: c.focus, spreadRadius: 4),
                    BoxShadow(color: c.surface, spreadRadius: 2),
                  ],
                )
              : null,
          height: widget.size.heightOf(context),
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              activeTrackColor: c.focus,
              inactiveTrackColor: c.borderControl,
              thumbColor: c.focus,
              disabledThumbColor: c.disabledForeground,
              disabledActiveTrackColor: c.disabledForeground,
              disabledInactiveTrackColor: c.disabledBackground,
              overlayColor: c.focus.withValues(alpha: 0.18),
              activeTickMarkColor: Colors.transparent,
              inactiveTickMarkColor: Colors.transparent,
            ),
            child: Slider(
              focusNode: _node,
              min: widget.min,
              max: _snap(widget.max),
              value: _current,
              divisions: _steps == 0 ? null : _steps,
              onChanged: disabled ? null : _change,
              semanticFormatterCallback: (v) =>
                  _snap(v).toString().replaceFirst(RegExp(r'\.0$'), ''),
            ),
          ),
        ),
      ),
    );
  }
}
