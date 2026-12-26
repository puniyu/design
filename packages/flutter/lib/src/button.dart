import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'icon.dart';

enum PButtonVariant { primary, secondary, ghost, danger }

class PButton extends StatelessWidget {
  const PButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.variant = PButtonVariant.primary,
    this.size = PSize.md,
    this.disabled = false,
    this.loading = false,
    this.focusNode,
  }) : _label = null;

  const PButton.icon({
    super.key,
    required Widget icon,
    required String label,
    required this.onPressed,
    this.variant = PButtonVariant.primary,
    this.size = PSize.md,
    this.disabled = false,
    this.loading = false,
    this.focusNode,
  }) : assert(label != ''),
       child = icon,
       _label = label;

  final Widget child;
  final String? _label;
  final VoidCallback? onPressed;
  final PButtonVariant variant;
  final PSize size;
  final bool disabled;
  final bool loading;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final off = disabled || onPressed == null;
    final busy = loading && !off;
    final button = TextButton(
      clipBehavior: Clip.none,
      focusNode: focusNode,
      onPressed: off
          ? null
          : busy
          ? () {}
          : onPressed,
      style: _style(context, off: off, busy: busy),
      child: _label == null ? child : ExcludeSemantics(child: child),
    );
    return MergeSemantics(
      child: Semantics(
        label: _label,
        liveRegion: busy,
        value: busy
            ? PuniyuLocalizations.of(context).t('common.loading')
            : null,
        child: MouseRegion(
          cursor: off
              ? SystemMouseCursors.forbidden
              : busy
              ? SystemMouseCursors.progress
              : SystemMouseCursors.click,
          child: AbsorbPointer(absorbing: off || busy, child: button),
        ),
      ),
    );
  }

  ButtonStyle _style(
    BuildContext context, {
    required bool off,
    required bool busy,
  }) {
    final c = Sakura.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final height = size.heightOf(context);
    final icon =
        _label != null ||
        variant == PButtonVariant.ghost && (child is Icon || child is PIcon);
    final inset = icon && variant == PButtonVariant.ghost;
    final fg = off
        ? c.disabledForeground
        : switch (variant) {
            PButtonVariant.primary => c.primaryForeground,
            PButtonVariant.danger => c.dangerForeground,
            _ => c.foreground,
          };
    Color background(Set<WidgetState> states) {
      if (off) return c.disabledBackground;
      if (variant == PButtonVariant.danger) return c.dangerBackground;
      final primary = variant == PButtonVariant.primary;
      if (!busy && states.contains(WidgetState.pressed))
        return primary ? c.primaryActive : c.surfaceActive;
      if (!busy && states.contains(WidgetState.hovered))
        return primary ? c.primaryHover : c.surfaceHover;
      if (primary) return c.primary;
      return variant == PButtonVariant.ghost ? Colors.transparent : c.surface;
    }

    BorderSide border(Set<WidgetState> states) {
      if (off) return BorderSide.none;
      final pressed = !busy && states.contains(WidgetState.pressed);
      final hovered = !busy && states.contains(WidgetState.hovered);
      if (variant == PButtonVariant.secondary)
        return BorderSide(
          color: pressed || hovered ? c.foregroundSecondary : c.borderControl,
        );
      if (variant == PButtonVariant.danger && (pressed || hovered))
        return BorderSide(color: fg, width: pressed ? 2 : 1);
      return BorderSide.none;
    }

    return ButtonStyle(
      visualDensity: VisualDensity.standard,
      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      minimumSize: WidgetStatePropertyAll(
        Size(icon || PSize.isTouch(context) ? height : 0, height),
      ),
      padding: WidgetStatePropertyAll(
        EdgeInsets.symmetric(
          horizontal: icon
              ? 0
              : size == PSize.sm
              ? SakuraSpacing.md
              : SakuraSpacing.lg,
        ),
      ),
      textStyle: WidgetStatePropertyAll(SakuraTypography.label.of(context)),
      iconSize: WidgetStatePropertyAll(size.iconSize),
      iconColor: WidgetStatePropertyAll(fg),
      foregroundColor: WidgetStatePropertyAll(fg),
      backgroundColor: inset
          ? const WidgetStatePropertyAll(Colors.transparent)
          : WidgetStateProperty.resolveWith(background),
      side: WidgetStateProperty.resolveWith(border),
      shape: const WidgetStatePropertyAll(
        RoundedRectangleBorder(borderRadius: Sakura.radius),
      ),
      overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      animationDuration: reduced ? SakuraMotion.instant : Sakura.fast,
      backgroundBuilder: (context, states, content) => Stack(
        clipBehavior: Clip.none,
        children: [
          if (inset)
            Positioned.fill(
              child: Center(
                child: SizedBox.square(
                  dimension: size.iconBackgroundSize,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: background(states),
                      borderRadius: BorderRadius.circular(size.iconRadius),
                    ),
                  ),
                ),
              ),
            ),
          content!,
          if (!off && states.contains(WidgetState.focused))
            _buttonFocusRing(
              c.focus,
              radius: inset ? size.iconRadius : SakuraRadius.md,
            ),
          if (busy)
            Positioned(
              left: 0,
              right: 0,
              bottom: 2,
              child: _Progress(color: fg, reduced: reduced),
            ),
        ],
      ),
    );
  }
}

ButtonLayerBuilder buttonFocusBuilder(
  Color color, {
  double radius = SakuraRadius.md,
}) =>
    (context, states, content) => focusFrame(
      color: color,
      radius: radius,
      focused:
          states.contains(WidgetState.focused) &&
          !states.contains(WidgetState.disabled),
      child: content!,
    );

Widget focusFrame({
  required Color color,
  required bool focused,
  required Widget child,
  double radius = 0,
}) => Stack(
  fit: StackFit.passthrough,
  clipBehavior: Clip.none,
  children: [
    child,
    if (focused) _buttonFocusRing(color, radius: radius),
  ],
);

Widget _buttonFocusRing(Color color, {required double radius}) {
  final ring = DecoratedBox(
    decoration: BoxDecoration(
      border: Border.all(color: color, width: 2),
      borderRadius: BorderRadius.circular(radius + 4),
    ),
  );
  return Positioned.fill(
    left: -4,
    right: -4,
    top: -4,
    bottom: -4,
    child: IgnorePointer(child: ring),
  );
}

class _Progress extends StatelessWidget {
  const _Progress({required this.color, required this.reduced});
  final Color color;
  final bool reduced;
  @override
  Widget build(BuildContext context) {
    final bar = Container(
      height: 2,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    return FractionallySizedBox(
      widthFactor: .3,
      child: reduced
          ? bar
          : RepeatingAnimationBuilder<Offset>(
              animatable: Tween(
                begin: const Offset(-.8, 0),
                end: const Offset(.8, 0),
              ),
              duration: const Duration(milliseconds: 800),
              curve: Curves.easeInOut,
              repeatMode: RepeatMode.reverse,
              builder: (context, offset, child) =>
                  FractionalTranslation(translation: offset, child: child),
              child: bar,
            ),
    );
  }
}
