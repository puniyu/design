import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import '../button.dart';
import 'composition.dart';

class Popup extends StatefulWidget {
  const Popup({
    super.key,
    required this.trigger,
    required this.builder,
    this.menu = false,
    this.tooltip,
    this.disabled = false,
    this.variant = PButtonVariant.primary,
    this.size = PSize.md,
    this.onPressed,
  });
  final Widget trigger;
  final Widget Function(VoidCallback close) builder;
  final bool menu, disabled;
  final String? tooltip;
  final VoidCallback? onPressed;
  final PButtonVariant variant;
  final PSize size;
  @override
  State<Popup> createState() => _PopupState();
}

class _PopupState extends State<Popup> {
  final portal = OverlayPortalController();
  final trigger = FocusNode();
  final panel = FocusNode(skipTraversal: true);
  final group = FocusNode(canRequestFocus: false);
  LocalHistoryEntry? entry;
  Timer? timer;
  bool hovering = false;
  bool get tip => widget.tooltip != null;
  bool get open => portal.isShowing;
  @override
  void initState() {
    super.initState();
    trigger.addListener(focused);
  }

  void focused() {
    if (tip) {
      if (trigger.hasFocus) {
        show();
      } else if (!hovering) {
        hide();
      }
    }
  }

  void enter(PointerEnterEvent event) {
    hovering = true;
    timer?.cancel();
    show();
  }

  void leave(PointerExitEvent event) {
    hovering = false;
    timer?.cancel();
    timer = Timer(const Duration(milliseconds: 150), () {
      if (!trigger.hasFocus) hide();
    });
  }

  void show([LogicalKeyboardKey? key]) {
    if (widget.disabled || open) return;
    portal.show();
    setState(() {});
    final route = ModalRoute.of(context);
    if (route != null) {
      entry = LocalHistoryEntry(
        impliesAppBarDismissal: false,
        onRemove: () {
          entry = null;
          if (mounted && open) {
            if (tip) {
              hide();
            } else {
              close();
            }
          }
        },
      );
      route.addLocalHistoryEntry(entry!);
    }
    if (tip) {
      FocusManager.instance.addEarlyKeyEventHandler(escape);
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && open) move(key ?? LogicalKeyboardKey.home);
    });
  }

  KeyEventResult escape(KeyEvent e) {
    if (e is KeyDownEvent &&
        e.logicalKey == LogicalKeyboardKey.escape &&
        open &&
        !isComposing &&
        (ModalRoute.of(context)?.isCurrent ?? true)) {
      hide();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void move(LogicalKeyboardKey key) {
    final nodes = panel.traversalDescendants.toList();
    if (nodes.isEmpty) {
      panel.requestFocus();
      return;
    }
    final index = nodes.indexWhere((n) => n.hasFocus);
    final next = switch (key) {
      LogicalKeyboardKey.end => nodes.length - 1,
      LogicalKeyboardKey.arrowUp => index <= 0 ? nodes.length - 1 : index - 1,
      LogicalKeyboardKey.arrowDown => (index + 1) % nodes.length,
      _ => 0,
    };
    nodes[next].requestFocus();
    final target = nodes[next].context;
    if (target != null) Scrollable.ensureVisible(target, alignment: .5);
  }

  void close() {
    hide();
    trigger.requestFocus();
  }

  void hide() {
    if (!open) return;
    if (tip) FocusManager.instance.removeEarlyKeyEventHandler(escape);
    portal.hide();
    entry?.remove();
    entry = null;
    setState(() {});
  }

  KeyEventResult keyEvent(FocusNode node, KeyEvent e) {
    if (e is KeyUpEvent || widget.disabled) return KeyEventResult.ignored;
    final key = e.logicalKey;
    if (open && key == LogicalKeyboardKey.escape) {
      if (isComposing) return KeyEventResult.ignored;
      if (tip) {
        hide();
      } else {
        close();
      }
      return KeyEventResult.handled;
    }
    if (widget.menu) {
      if (open && key == LogicalKeyboardKey.tab) {
        final backwards = HardwareKeyboard.instance.isShiftPressed;
        close();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted || open) return;
          if (backwards) {
            trigger.previousFocus();
          } else {
            trigger.nextFocus();
          }
        });
        return KeyEventResult.handled;
      }
      if (const [
        LogicalKeyboardKey.arrowDown,
        LogicalKeyboardKey.arrowUp,
        LogicalKeyboardKey.home,
        LogicalKeyboardKey.end,
      ].contains(key)) {
        if (open) {
          move(key);
        } else {
          show(key);
        }
        return KeyEventResult.handled;
      }
    }
    return KeyEventResult.ignored;
  }

  @override
  void didUpdateWidget(Popup old) {
    super.didUpdateWidget(old);
    if (widget.disabled && open)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.disabled) hide();
      });
  }

  @override
  void dispose() {
    timer?.cancel();
    if (tip && open) FocusManager.instance.removeEarlyKeyEventHandler(escape);
    final history = entry;
    if (history != null)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        history.remove();
      });
    trigger.dispose();
    panel.dispose();
    group.dispose();
    super.dispose();
  }

  Widget region(Widget child) => TapRegion(
    groupId: this,
    onTapOutside: (_) {
      if (open) hide();
    },
    child: tip
        ? MouseRegion(onEnter: enter, onExit: leave, child: child)
        : child,
  );
  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: group,
      onKeyEvent: keyEvent,
      onFocusChange: (value) {
        if (!value && !tip && open) hide();
      },
      child: OverlayPortal.overlayChildLayoutBuilder(
        controller: portal,
        overlayChildBuilder: (context, info) {
          final c = Sakura.of(context);
          final anchor = MatrixUtils.transformRect(
            info.childPaintTransform,
            Offset.zero & info.childSize,
          );
          final bounds =
              (MediaQuery.viewPaddingOf(context) +
                      const EdgeInsets.all(SakuraSpacing.sm))
                  .deflateRect(Offset.zero & info.overlaySize);
          final bottom = math.min(
            bounds.bottom,
            info.overlaySize.height -
                MediaQuery.viewInsetsOf(context).bottom -
                SakuraSpacing.sm,
          );
          final below = bottom - anchor.bottom - 6;
          final above = anchor.top - bounds.top - 6;
          final up = tip
              ? above >= 48 || above > below
              : below < 200 && above > below;
          final width = math.min(
            math.max(0.0, bounds.width),
            widget.menu ? math.max(144.0, anchor.width) : 280.0,
          );
          final left = (tip ? anchor.center.dx - width / 2 : anchor.left)
              .clamp(bounds.left, math.max(bounds.left, bounds.right - width))
              .toDouble();
          return Positioned(
            left: left,
            width: width,
            top: up ? null : anchor.bottom + 6,
            bottom: up ? info.overlaySize.height - anchor.top + 6 : null,
            child: Align(
              alignment: Alignment.center,
              heightFactor: 1,
              child: region(
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: c.surfaceRaised,
                    borderRadius: BorderRadius.circular(
                      tip ? SakuraRadius.md : SakuraRadius.lg,
                    ),
                    border: Border.all(color: c.border),
                    boxShadow: const [SakuraShadow.md],
                  ),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      maxHeight: math.max(0, up ? above : below),
                      minWidth: tip ? 0 : width,
                    ),
                    child: SingleChildScrollView(
                      padding: widget.menu
                          ? const EdgeInsets.all(SakuraSpacing.xs)
                          : tip
                          ? const EdgeInsets.symmetric(
                              vertical: 6,
                              horizontal: 10,
                            )
                          : const EdgeInsets.all(SakuraSpacing.lg),
                      child: DefaultTextStyle(
                        style: Sakura.textStyle(
                          context,
                          size: tip
                              ? SakuraTypography.smallLabel.size
                              : SakuraTypography.body.size,
                          height: SakuraTypography.body.height,
                        ).copyWith(color: c.foreground),
                        child: Focus(
                          focusNode: panel,
                          canRequestFocus: !tip,
                          child: widget.builder(close),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        child: region(
          Semantics(
            expanded: tip ? null : open,
            tooltip: widget.tooltip,
            child: PButton(
              focusNode: trigger,
              disabled: widget.disabled,
              size: widget.size,
              variant: widget.variant,
              onPressed: () {
                if (tip) {
                  widget.onPressed?.call();
                } else if (open) {
                  close();
                } else {
                  show();
                }
              },
              child: widget.trigger,
            ),
          ),
        ),
      ),
    );
  }
}
