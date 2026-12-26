import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class Toggle extends StatefulWidget {
  const Toggle({
    super.key,
    required this.value,
    required this.label,
    required this.size,
    required this.onChanged,
    this.focusNode,
    this.indeterminate = false,
    this.isSwitch = false,
  });
  final bool value, indeterminate, isSwitch;
  final String label;
  final PSize size;
  final ValueChanged<bool>? onChanged;
  final FocusNode? focusNode;
  @override
  State<Toggle> createState() => _ToggleState();
}

class _ToggleState extends State<Toggle> {
  bool focused = false, hovered = false, pressed = false;
  @override
  void didUpdateWidget(Toggle oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.onChanged == null) pressed = false;
  }

  void toggleValue() => widget.onChanged?.call(!widget.value);
  @override
  Widget build(BuildContext context) {
    final enabled = widget.onChanged != null;
    return MergeSemantics(
      child: Semantics(
        enabled: enabled,
        checked: widget.isSwitch ? null : widget.value && !widget.indeterminate,
        mixed: widget.indeterminate ? true : null,
        toggled: widget.isSwitch ? widget.value : null,
        onTap: enabled ? toggleValue : null,
        child: FocusableActionDetector(
          enabled: enabled,
          focusNode: widget.focusNode,
          mouseCursor: enabled
              ? SystemMouseCursors.click
              : SystemMouseCursors.forbidden,
          onShowFocusHighlight: (v) => setState(() => focused = v),
          onShowHoverHighlight: (v) => setState(() => hovered = v),
          actions: {
            ActivateIntent: CallbackAction<ActivateIntent>(
              onInvoke: (_) {
                toggleValue();
                return null;
              },
            ),
          },
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            excludeFromSemantics: true,
            onTapDown: enabled ? (_) => setState(() => pressed = true) : null,
            onTapCancel: enabled ? () => setState(() => pressed = false) : null,
            onTapUp: enabled ? (_) => setState(() => pressed = false) : null,
            onTap: enabled ? toggleValue : null,
            child: ToggleVisual(
              label: widget.label,
              size: widget.size,
              selected: widget.value || widget.indeterminate,
              disabled: !enabled,
              focused: focused,
              hovered: hovered,
              pressed: pressed,
              isSwitch: widget.isSwitch,
              indeterminate: widget.indeterminate,
            ),
          ),
        ),
      ),
    );
  }
}

class ToggleVisual extends StatelessWidget {
  const ToggleVisual({
    super.key,
    required this.label,
    required this.size,
    required this.selected,
    required this.disabled,
    required this.focused,
    required this.hovered,
    this.pressed = false,
    this.radio = false,
    this.segmented = false,
    this.isSwitch = false,
    this.indeterminate = false,
  });
  final String label;
  final PSize size;
  final bool selected,
      disabled,
      focused,
      hovered,
      pressed,
      radio,
      segmented,
      isSwitch,
      indeterminate;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final d = size.iconSize;
    final bg = disabled
        ? c.disabledBackground
        : selected
        ? pressed
              ? c.primaryActive
              : hovered
              ? c.primaryHover
              : c.primary
        : pressed
        ? c.surfaceActive
        : hovered
        ? c.surfaceHover
        : segmented
        ? Colors.transparent
        : c.surface;
    final fg = disabled
        ? c.disabledForeground
        : selected
        ? c.primaryForeground
        : c.borderControl;
    final border = disabled
        ? c.disabledForeground
        : selected
        ? c.checkedBorder
        : hovered || pressed
        ? c.foregroundSecondary
        : c.borderControl;
    final radius = BorderRadius.circular(
      segmented
          ? SakuraRadius.md
          : radio || isSwitch
          ? d
          : SakuraRadius.xs,
    );
    final duration = MediaQuery.disableAnimationsOf(context)
        ? SakuraMotion.instant
        : SakuraMotion.fast;
    final height = size.heightOf(context);
    final text = Text(
      label,
      style: SakuraTypography.label
          .of(context)
          .copyWith(
            color: disabled || segmented && selected ? fg : c.foreground,
            fontWeight: segmented && selected
                ? FontWeight.w700
                : SakuraTypography.labelWeight,
          ),
    );
    Widget frame(Widget child) => AnimatedContainer(
      duration: duration,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: radius,
        border: Border.all(
          color: segmented && !selected ? Colors.transparent : border,
        ),
        boxShadow: focused && !disabled
            ? [
                BoxShadow(
                  color: c.focus,
                  spreadRadius: 4,
                  blurStyle: BlurStyle.outer,
                ),
                BoxShadow(
                  color: segmented ? c.surfaceMuted : c.surface,
                  spreadRadius: 2,
                  blurStyle: BlurStyle.outer,
                ),
              ]
            : null,
      ),
      child: child,
    );
    final constraints = BoxConstraints(
      minHeight: height,
      minWidth: height >= SakuraSize.touch ? SakuraSize.touch : 0,
    );
    if (segmented)
      return frame(
        Container(
          constraints: BoxConstraints(
            minHeight: height - 2,
            minWidth: height - 2,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Center(widthFactor: 1, heightFactor: 1, child: text),
        ),
      );
    final indicator = SizedBox(
      width: isSwitch ? d * 1.8 : d,
      height: d,
      child: frame(
        isSwitch
            ? Padding(
                padding: const EdgeInsets.all(2),
                child: AnimatedAlign(
                  duration: duration,
                  alignment: selected
                      ? AlignmentDirectional.centerEnd
                      : AlignmentDirectional.centerStart,
                  child: Container(
                    width: d - 6,
                    height: d - 6,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: fg,
                    ),
                  ),
                ),
              )
            : Center(
                child: !selected
                    ? null
                    : radio
                    ? Container(
                        width: (d - 2) / 2,
                        height: (d - 2) / 2,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: fg,
                        ),
                      )
                    : indeterminate
                    ? Container(width: (d - 2) * .6, height: 2, color: fg)
                    : Icon(Icons.check, size: d - 2, color: fg),
              ),
      ),
    );
    return ConstrainedBox(
      constraints: constraints,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          indicator,
          if (label.isNotEmpty) ...[
            const SizedBox(width: SakuraSpacing.sm),
            Flexible(child: text),
          ],
        ],
      ),
    );
  }
}
