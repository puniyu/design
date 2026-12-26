import 'dart:ui' show SemanticsRole;

import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';

class PNavigationItem<T> {
  const PNavigationItem({
    required this.value,
    required this.label,
    this.disabled = false,
  });
  final T value;
  final String label;
  final bool disabled;
}

mixin NavigationFocus<T, W extends StatefulWidget> on State<W> {
  final _nodes = <T, FocusNode>{};
  FocusNode node(T value) => _nodes.putIfAbsent(value, () => FocusNode());
  @override
  void dispose() {
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  Widget keyboard({
    required List<T> enabled,
    required Widget child,
    ValueChanged<T>? select,
    bool vertical = false,
    void Function(T, bool)? branch,
  }) {
    final available = enabled.toSet();
    _nodes.removeWhere((value, n) {
      if (available.contains(value)) return false;
      n.dispose();
      return true;
    });
    return Focus(
      canRequestFocus: false,
      onKeyEvent: (_, event) {
        final keys = HardwareKeyboard.instance;
        if (event is KeyUpEvent ||
            keys.isAltPressed ||
            keys.isMetaPressed ||
            keys.isControlPressed)
          return KeyEventResult.ignored;
        final i = enabled.indexWhere((v) => node(v).hasFocus);
        if (i < 0) return KeyEventResult.ignored;
        final key = event.logicalKey;
        final right = key == LogicalKeyboardKey.arrowRight;
        final left = key == LogicalKeyboardKey.arrowLeft;
        if (branch != null && (left || right)) {
          branch(enabled[i], right);
          return KeyEventResult.handled;
        }
        int target;
        if (key == LogicalKeyboardKey.home) {
          target = 0;
        } else if (key == LogicalKeyboardKey.end) {
          target = enabled.length - 1;
        } else if (left || vertical && key == LogicalKeyboardKey.arrowUp) {
          target = (i - 1) % enabled.length;
        } else if (right || vertical && key == LogicalKeyboardKey.arrowDown) {
          target = (i + 1) % enabled.length;
        } else {
          return KeyEventResult.ignored;
        }
        node(enabled[target]).requestFocus();
        select?.call(enabled[target]);
        return KeyEventResult.handled;
      },
      child: child,
    );
  }
}

class NavigationButton extends StatelessWidget {
  const NavigationButton({
    super.key,
    required this.child,
    required this.onPressed,
    this.focusNode,
    this.selected,
    this.expanded,
    this.finished = false,
    this.secondary = false,
    this.padding = const EdgeInsets.symmetric(horizontal: SakuraSpacing.sm),
    this.height,
    this.link = false,
    this.tab = false,
  });
  final Widget child;
  final VoidCallback? onPressed;
  final FocusNode? focusNode;
  final bool? selected, expanded;
  final bool finished, secondary, link, tab;
  final EdgeInsets padding;
  final double? height;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final h = height ?? PSize.md.heightOf(context);
    final active = selected == true;
    final fg = onPressed == null
        ? c.disabledForeground
        : active
        ? c.accentForeground
        : finished
        ? c.successForeground
        : secondary
        ? c.foregroundSecondary
        : c.foreground;
    String? disabledText;
    if (kIsWeb && onPressed == null && (link || tab)) {
      disabledText = PuniyuLocalizations.of(context)
          .t(tab ? 'common.disabled' : 'common.unavailable');
    }
    final button = Semantics(
      hint: tab ? disabledText : null,
      role: tab ? SemanticsRole.tab : null,
      enabled: onPressed != null,
      selected: selected,
      expanded: expanded,
      link: link ? true : null,
      child: TextButton(
        clipBehavior: Clip.none,
        isSemanticButton: !link && !tab,
        focusNode: focusNode,
        onPressed: onPressed,
        style: ButtonStyle(
          visualDensity: VisualDensity.standard,
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
          minimumSize: WidgetStatePropertyAll(Size(h, h)),
          padding: WidgetStatePropertyAll(padding),
          foregroundColor: WidgetStatePropertyAll(fg),
          overlayColor: const WidgetStatePropertyAll(Colors.transparent),
          textStyle: WidgetStatePropertyAll(
            TextStyle(
              fontSize: SakuraTypography.body.size,
              height: SakuraTypography.body.height,
              fontWeight: active
                  ? FontWeight.w600
                  : SakuraTypography.body.weight,
            ),
          ),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(SakuraRadius.sm),
            ),
          ),
          backgroundBuilder: buttonFocusBuilder(
            c.focus,
            radius: SakuraRadius.sm,
          ),
          backgroundColor: WidgetStateProperty.resolveWith((s) {
            if (onPressed == null) return c.disabledBackground;
            if (active || finished) {
              final base = active ? c.accentBackground : c.successBackground;
              if (s.contains(WidgetState.pressed))
                return Color.alphaBlend(fg.withValues(alpha: .12), base);
              if (s.contains(WidgetState.hovered))
                return Color.alphaBlend(fg.withValues(alpha: .06), base);
              return base;
            }
            if (s.contains(WidgetState.pressed)) return c.surfaceActive;
            if (s.contains(WidgetState.hovered)) return c.surfaceHover;
            return Colors.transparent;
          }),
          animationDuration: MediaQuery.disableAnimationsOf(context)
              ? SakuraMotion.instant
              : SakuraMotion.fast,
        ),
        child: tab && active
            ? DecoratedBox(
                decoration: BoxDecoration(
                  border: Border(bottom: BorderSide(color: fg, width: 2)),
                ),
                child: child,
              )
            : !tab && disabledText != null
            ? Semantics(label: disabledText, child: child)
            : child,
      ),
    );
    return MergeSemantics(child: button);
  }
}
