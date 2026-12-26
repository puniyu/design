import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';

enum PScrollAxis { vertical, horizontal, both }

class PScrollArea extends StatefulWidget {
  const PScrollArea({
    super.key,
    required this.child,
    String? label,
    this.maxHeight = 240,
    this.axis = PScrollAxis.vertical,
  }) : _label = label,
       assert(maxHeight >= 0);
  final Widget child;
  final String? _label;
  String get label =>
      _label ?? PuniyuLocalizations.fallback.t('navigation.scrollArea');
  final double maxHeight;
  final PScrollAxis axis;
  @override
  State<PScrollArea> createState() => _ScrollAreaState();
}

class _ScrollAreaState extends State<PScrollArea> {
  final x = ScrollController(), y = ScrollController();
  bool focused = false;
  @override
  void dispose() {
    x.dispose();
    y.dispose();
    super.dispose();
  }

  KeyEventResult handle(FocusNode node, KeyEvent event) {
    final keyboard = HardwareKeyboard.instance;
    if (event is KeyUpEvent ||
        keyboard.isAltPressed ||
        keyboard.isControlPressed ||
        keyboard.isMetaPressed)
      return KeyEventResult.ignored;
    final key = event.logicalKey;
    final controller =
        key == LogicalKeyboardKey.arrowLeft ||
            key == LogicalKeyboardKey.arrowRight ||
            !y.hasClients
        ? x
        : y;
    if (!controller.hasClients) return KeyEventResult.ignored;
    final pos = controller.position;
    final target = switch (key) {
      LogicalKeyboardKey.arrowLeft => pos.pixels - 48,
      LogicalKeyboardKey.arrowRight => pos.pixels + 48,
      LogicalKeyboardKey.arrowUp when controller == y => pos.pixels - 48,
      LogicalKeyboardKey.arrowDown when controller == y => pos.pixels + 48,
      LogicalKeyboardKey.pageUp => pos.pixels - pos.viewportDimension,
      LogicalKeyboardKey.pageDown => pos.pixels + pos.viewportDimension,
      LogicalKeyboardKey.home => pos.minScrollExtent,
      LogicalKeyboardKey.end => pos.maxScrollExtent,
      _ => null,
    };
    if (target == null) return KeyEventResult.ignored;
    controller.jumpTo(target.clamp(pos.minScrollExtent, pos.maxScrollExtent));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final c = Sakura.of(context);
    final horizontal = widget.axis != PScrollAxis.vertical;
    final vertical = widget.axis != PScrollAxis.horizontal;
    Widget content = widget.child;
    if (horizontal)
      content = SingleChildScrollView(
        primary: false,
        controller: x,
        scrollDirection: Axis.horizontal,
        child: content,
      );
    if (vertical)
      content = SingleChildScrollView(
        primary: false,
        controller: y,
        child: content,
      );
    Widget bar(
      Axis axis,
      ScrollController controller,
      int depth,
      Widget child,
    ) => RawScrollbar(
      controller: controller,
      thumbColor: c.foregroundSecondary,
      thickness: 6,
      radius: const Radius.circular(3),
      notificationPredicate: (n) => n.depth == depth && n.metrics.axis == axis,
      child: child,
    );
    if (horizontal)
      content = bar(Axis.horizontal, x, vertical ? 1 : 0, content);
    if (vertical) content = bar(Axis.vertical, y, 0, content);
    return Semantics(
      container: true,
      label: widget._label ?? t('navigation.scrollArea'),
      child: Focus(
        onFocusChange: (v) => setState(() => focused = v),
        onKeyEvent: handle,
        child: focusFrame(
          color: c.focus,
          focused: focused,
          child: Container(
            width: double.infinity,
            constraints: BoxConstraints(maxHeight: widget.maxHeight),

            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context)
                  .copyWith(scrollbars: false),
              child: content,
            ),
          ),
        ),
      ),
    );
  }
}
