import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PContextMenuItem {
  const PContextMenuItem({
    required this.label,
    required this.value,
    this.disabled = false,
  });
  final String label, value;
  final bool disabled;
}

class PContextMenu extends StatefulWidget {
  const PContextMenu({
    super.key,
    required this.child,
    required this.items,
    this.disabled = false,
    this.onSelect,
  });
  final Widget child;
  final List<PContextMenuItem> items;
  final bool disabled;
  final ValueChanged<String>? onSelect;
  @override
  State<PContextMenu> createState() => _PContextMenuState();
}

class _PContextMenuState extends State<PContextMenu> {
  final controller = MenuController();
  final trigger = FocusNode();
  final first = FocusNode();
  bool focused = false;

  @override
  void dispose() {
    trigger.dispose();
    first.dispose();
    super.dispose();
  }

  @override
  void didUpdateWidget(PContextMenu oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled && controller.isOpen) controller.close();
  }

  void open([Offset? position]) {
    if (widget.disabled || widget.items.isEmpty) return;
    trigger.requestFocus();
    controller.open(position: position);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && controller.isOpen && first.context != null)
        first.requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Sakura.of(context);
    final index = widget.items.indexWhere((item) => !item.disabled);
    return MenuAnchor(
      controller: controller,
      childFocusNode: trigger,
      onClose: () {
        if (mounted && !widget.disabled) trigger.requestFocus();
      },
      style: MenuStyle(
        backgroundColor: WidgetStatePropertyAll(colors.surfaceRaised),
      ),
      menuChildren: [
        for (final (i, item) in widget.items.indexed)
          MenuItemButton(
            focusNode: i == index ? first : null,
            onPressed: item.disabled
                ? null
                : () => widget.onSelect?.call(item.value),
            child: Text(
              item.label,
              style: TextStyle(
                color: item.disabled
                    ? colors.foregroundSecondary
                    : colors.foreground,
              ),
            ),
          ),
      ],
      child: Focus(
        focusNode: trigger,
        onFocusChange: (value) => setState(() => focused = value),
        canRequestFocus: !widget.disabled,
        onKeyEvent: (_, event) {
          if (event is! KeyDownEvent || widget.disabled)
            return KeyEventResult.ignored;
          final key = event.logicalKey;
          if (key == LogicalKeyboardKey.contextMenu ||
              key == LogicalKeyboardKey.enter ||
              key == LogicalKeyboardKey.space ||
              (key == LogicalKeyboardKey.f10 &&
                  HardwareKeyboard.instance.isShiftPressed)) {
            open();
            return KeyEventResult.handled;
          }
          return KeyEventResult.ignored;
        },
        child: Semantics(
          button: true,
          enabled: !widget.disabled,
          onTap: widget.disabled ? null : open,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onSecondaryTapDown: widget.disabled
                ? null
                : (event) => open(event.localPosition),
            onLongPressStart: widget.disabled
                ? null
                : (event) => open(event.localPosition),
            child: Container(
              constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
              foregroundDecoration: focused
                  ? BoxDecoration(
                      border: Border.all(
                        color: colors.focus,
                        width: 2,
                        strokeAlign: BorderSide.strokeAlignOutside,
                      ),
                    )
                  : null,
              child: Align(
                widthFactor: 1,
                heightFactor: 1,
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
