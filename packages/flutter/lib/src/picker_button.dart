import 'package:flutter/gestures.dart' show kPrimaryButton;
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';

class PickerButton extends StatefulWidget {
  const PickerButton({
    required this.size,
    required this.focusNode,
    required this.disabled,
    required this.onPressed,
    required this.icon,
    required this.child,
  });
  final PSize size;
  final FocusNode? focusNode;
  final bool disabled;
  final VoidCallback? onPressed;
  final IconData icon;
  final Widget child;
  @override
  State<PickerButton> createState() => _PickerButtonState();
}

class _PickerButtonState extends State<PickerButton> {
  bool hovered = false;
  int? pointer;
  @override
  void didUpdateWidget(PickerButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.disabled || widget.onPressed == null) pointer = null;
  }

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final size = widget.size;
    final height = size.heightOf(context);
    final enabled = !widget.disabled && widget.onPressed != null;
    final fg = enabled ? c.foreground : c.disabledForeground;
    void release(PointerEvent event) {
      if (pointer == event.pointer) setState(() => pointer = null);
    }

    return TextButton(
      clipBehavior: Clip.none,
      focusNode: widget.focusNode,
      onPressed: enabled ? widget.onPressed : null,
      style: ButtonStyle(
        visualDensity: VisualDensity.standard,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        minimumSize: WidgetStatePropertyAll(Size.square(height)),
        padding: WidgetStatePropertyAll(
          EdgeInsetsDirectional.only(
            start: size == PSize.sm ? SakuraSpacing.md : SakuraSpacing.lg,
          ),
        ),
        backgroundColor: WidgetStatePropertyAll(
          enabled ? c.surface : c.disabledBackground,
        ),
        foregroundColor: WidgetStatePropertyAll(fg),
        textStyle: WidgetStatePropertyAll(SakuraTypography.label.of(context)),
        shape: const WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: Sakura.radius),
        ),
        side: WidgetStateProperty.resolveWith(
          (states) => !enabled
              ? BorderSide.none
              : BorderSide(
                  color:
                      states.contains(WidgetState.hovered) ||
                          states.contains(WidgetState.pressed)
                      ? c.foregroundSecondary
                      : c.borderControl,
                ),
        ),
        backgroundBuilder: buttonFocusBuilder(c.focus),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
        splashFactory: NoSplash.splashFactory,
        animationDuration: MediaQuery.disableAnimationsOf(context)
            ? SakuraMotion.instant
            : Sakura.fast,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: SakuraSpacing.xs,
        children: [
          Flexible(child: widget.child),
          MouseRegion(
            onEnter: (_) => setState(() => hovered = true),
            onExit: (_) => setState(() => hovered = false),
            child: Listener(
              behavior: HitTestBehavior.opaque,
              onPointerDown: enabled
                  ? (event) {
                      if (event.buttons == kPrimaryButton && pointer == null)
                        setState(() => pointer = event.pointer);
                    }
                  : null,
              onPointerUp: release,
              onPointerCancel: release,
              child: SizedBox.square(
                dimension: height,
                child: Center(
                  child: SizedBox.square(
                    dimension: size.iconBackgroundSize,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: !enabled
                            ? Colors.transparent
                            : pointer != null
                            ? c.surfaceActive
                            : hovered
                            ? c.surfaceHover
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(size.iconRadius),
                      ),
                      child: Center(
                        child: Icon(
                          widget.icon,
                          color: fg,
                          size: size.iconSize,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
