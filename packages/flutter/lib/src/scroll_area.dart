import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

enum PScrollAxis { vertical, horizontal, both }

class PScrollArea extends StatefulWidget {
  const PScrollArea({
    super.key,
    required this.child,
    this.label = '滚动区域',
    this.maxHeight = 240,
    this.axis = PScrollAxis.vertical,
  }) : assert(maxHeight >= 0);
  final Widget child;
  final String label;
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
      label: widget.label,
      child: Focus(
        onFocusChange: (v) => setState(() => focused = v),
        onKeyEvent: handle,
        child: Container(
          width: double.infinity,
          constraints: BoxConstraints(maxHeight: widget.maxHeight),
          foregroundDecoration: focused
              ? BoxDecoration(border: Border.all(color: c.focus, width: 2))
              : null,
          child: ScrollConfiguration(
            behavior: ScrollConfiguration.of(context)
                .copyWith(scrollbars: false),
            child: content,
          ),
        ),
      ),
    );
  }
}
