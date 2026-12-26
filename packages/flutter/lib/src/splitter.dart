import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'package:flutter/gestures.dart' show DragStartBehavior;

import 'button.dart';

class PSplitter extends StatefulWidget {
  const PSplitter({
    super.key,
    required this.value,
    required this.onValueChange,
    required this.first,
    required this.second,
    this.axis = Axis.horizontal,
    this.min = 0,
    this.max = 100,
    String? label,
  }) : _label = label;
  final double value, min, max;
  final ValueChanged<double> onValueChange;
  final Widget first, second;
  final Axis axis;
  final String? _label;
  String get label =>
      _label ?? PuniyuLocalizations.fallback.t('navigation.splitter');
  @override
  State<PSplitter> createState() => _SplitterState();
}

class _SplitterState extends State<PSplitter> {
  final focus = FocusNode();
  bool hovered = false, focused = false;
  double? origin;
  double start = 0;
  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final c = Sakura.of(context);
    final vertical = widget.axis == Axis.vertical;
    final lower = widget.min.isNaN ? 0.0 : widget.min.clamp(0.0, 100.0);
    final upper = widget.max.clamp(lower, 100.0);
    final position = (widget.value.isNaN ? 0.0 : widget.value).clamp(
      lower,
      upper,
    );
    void update(double v) {
      final next = v.clamp(lower, upper);
      if (next != position) widget.onValueChange(next);
    }

    String percent(double v) => '${v == v.round() ? v.round() : v}%';
    return LayoutBuilder(
      builder: (context, box) {
        final length = vertical ? box.constrainHeight(240) : box.maxWidth;
        final handle = PSize.sm.heightOf(context).clamp(0.0, length);
        final available = length - handle;
        double coord(Offset p) => vertical ? p.dy : p.dx;
        void begin(DragStartDetails d) {
          focus.requestFocus();
          setState(() {
            origin = coord(d.globalPosition);
            start = position;
          });
        }

        void move(DragUpdateDetails d) {
          if (origin != null && available > 0)
            update(
              start +
                  ((coord(d.globalPosition) - origin!) * 100 / available)
                      .round(),
            );
        }

        void end() => setState(() => origin = null);
        Widget pane(Widget child, double extent) => SizedBox(
          width: vertical ? null : extent,
          height: vertical ? extent : null,
          child: SingleChildScrollView(primary: false, child: child),
        );
        final grip = Semantics(
          container: true,
          label: widget._label ?? t('navigation.splitter'),
          slider: true,
          value: percent(position),
          increasedValue: percent((position + 1).clamp(lower, upper)),
          decreasedValue: percent((position - 1).clamp(lower, upper)),
          onIncrease: position < upper ? () => update(position + 1) : null,
          onDecrease: position > lower ? () => update(position - 1) : null,
          child: Focus(
            focusNode: focus,
            onFocusChange: (v) => setState(() => focused = v),
            onKeyEvent: (node, event) {
              final keyboard = HardwareKeyboard.instance;
              if (event is KeyUpEvent ||
                  keyboard.isAltPressed ||
                  keyboard.isControlPressed ||
                  keyboard.isMetaPressed)
                return KeyEventResult.ignored;
              final key = event.logicalKey;
              if (key == LogicalKeyboardKey.home) {
                update(lower);
              } else if (key == LogicalKeyboardKey.end) {
                update(upper);
              } else if (key ==
                  (vertical
                      ? LogicalKeyboardKey.arrowUp
                      : LogicalKeyboardKey.arrowLeft)) {
                update(position - 1);
              } else if (key ==
                  (vertical
                      ? LogicalKeyboardKey.arrowDown
                      : LogicalKeyboardKey.arrowRight)) {
                update(position + 1);
              } else {
                return KeyEventResult.ignored;
              }
              return KeyEventResult.handled;
            },
            child: MouseRegion(
              cursor: vertical
                  ? SystemMouseCursors.resizeRow
                  : SystemMouseCursors.resizeColumn,
              onEnter: (_) => setState(() => hovered = true),
              onExit: (_) => setState(() => hovered = false),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: focus.requestFocus,
                dragStartBehavior: DragStartBehavior.down,
                onVerticalDragStart: vertical ? begin : null,
                onHorizontalDragStart: vertical ? null : begin,
                onVerticalDragUpdate: vertical ? move : null,
                onHorizontalDragUpdate: vertical ? null : move,
                onVerticalDragCancel: vertical ? end : null,
                onHorizontalDragCancel: vertical ? null : end,
                onVerticalDragEnd: vertical ? (_) => end() : null,
                onHorizontalDragEnd: vertical ? null : (_) => end(),
                child: focusFrame(
                  color: c.focus,
                  focused: focused,
                  radius: SakuraRadius.md,
                  child: Container(
                    width: vertical ? double.infinity : handle,
                    height: vertical ? handle : null,
                    constraints: vertical
                        ? null
                        : const BoxConstraints(minHeight: SakuraSize.touch),
                    decoration: BoxDecoration(
                      borderRadius: Sakura.radius,

                      color: origin != null
                          ? c.surfaceActive
                          : hovered
                          ? c.surfaceHover
                          : null,
                    ),
                    child: Center(
                      heightFactor: 1,
                      child: Container(
                        width: vertical ? 32 : 4,
                        height: vertical ? 4 : 32,
                        decoration: BoxDecoration(
                          color: c.foregroundSecondary,
                          borderRadius: BorderRadius.circular(SakuraRadius.xs),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        final first = available * position / 100;
        return Flex(
          direction: widget.axis,
          mainAxisSize: MainAxisSize.min,
          children: [
            pane(widget.first, first),
            grip,
            pane(widget.second, available - first),
          ],
        );
      },
    );
  }
}
