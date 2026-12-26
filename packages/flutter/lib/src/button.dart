import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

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
    final c = Sakura.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final height = size.heightOf(context);
    final icon = _label != null;
    final off = disabled || onPressed == null;
    final busy = loading && !off;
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
      if (variant == PButtonVariant.secondary)
        return BorderSide(
          color: pressed ? c.foregroundSecondary : c.borderControl,
        );
      if (variant == PButtonVariant.danger &&
          !busy &&
          (pressed || states.contains(WidgetState.hovered)))
        return BorderSide(color: fg, width: pressed ? 2 : 1);
      return BorderSide.none;
    }

    return Semantics(
      label: _label,
      enabled: !off && !busy,
      liveRegion: busy,
      value: busy
          ? (Localizations.localeOf(context).languageCode == 'zh'
                ? '加载中'
                : 'Loading')
          : null,
      child: TextButton(
        focusNode: focusNode,
        onPressed: off
            ? null
            : busy
            ? () {}
            : onPressed,
        style: ButtonStyle(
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
                  ? 12
                  : 16,
            ),
          ),
          textStyle: WidgetStatePropertyAll(
            Sakura.textStyle(context, size: 14, height: 1.4),
          ),
          iconSize: WidgetStatePropertyAll(size.iconSize),
          iconColor: WidgetStatePropertyAll(fg),
          foregroundColor: WidgetStatePropertyAll(fg),
          backgroundColor: WidgetStateProperty.resolveWith(background),
          side: WidgetStateProperty.resolveWith(border),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: Sakura.radius),
          ),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          splashFactory: NoSplash.splashFactory,
          mouseCursor: WidgetStatePropertyAll(
            off
                ? SystemMouseCursors.forbidden
                : busy
                ? SystemMouseCursors.progress
                : SystemMouseCursors.click,
          ),
          animationDuration: reduced ? Duration.zero : Sakura.fast,
          backgroundBuilder: (context, states, content) => Stack(
            clipBehavior: Clip.none,
            children: [
              content!,
              if (states.contains(WidgetState.focused))
                Positioned.fill(
                  left: -4,
                  right: -4,
                  top: -4,
                  bottom: -4,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        border: Border.all(color: c.focus, width: 2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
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
        ),
        child: icon ? ExcludeSemantics(child: child) : child,
      ),
    );
  }
}

class _Progress extends StatefulWidget {
  const _Progress({required this.color, required this.reduced});
  final Color color;
  final bool reduced;
  @override
  State<_Progress> createState() => _ProgressState();
}

class _ProgressState extends State<_Progress>
    with SingleTickerProviderStateMixin {
  late final AnimationController controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 800),
  );
  @override
  void initState() {
    super.initState();
    if (!widget.reduced) controller.repeat(reverse: true);
  }

  @override
  void didUpdateWidget(_Progress oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.reduced != widget.reduced) {
      if (widget.reduced) {
        controller.stop();
      } else {
        controller.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bar = Container(
      height: 2,
      decoration: BoxDecoration(
        color: widget.color,
        borderRadius: BorderRadius.circular(2),
      ),
    );
    return FractionallySizedBox(
      widthFactor: .3,
      child: widget.reduced
          ? bar
          : SlideTransition(
              position: Tween(
                begin: const Offset(-.8, 0),
                end: const Offset(.8, 0),
              ).chain(CurveTween(curve: Curves.easeInOut)).animate(controller),
              child: bar,
            ),
    );
  }
}
