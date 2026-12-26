import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'overlay/composition.dart';
import 'toast.dart';

typedef PDialogBuilder = Widget Function(VoidCallback close);

class PDialog extends StatefulWidget {
  const PDialog({
    super.key,
    required this.open,
    required this.onOpenChange,
    required this.title,
    this.beforeClose,
    this.child,
    this.footer,
    this.builder,
  });
  final bool open;
  final ValueChanged<bool> onOpenChange;
  final String title;
  final FutureOr<bool> Function()? beforeClose;
  final Widget? child;
  final PDialogBuilder? footer, builder;
  Alignment get alignment => Alignment.center;
  @override
  State<PDialog> createState() => _PDialogState();
}

class _PDialogState extends State<PDialog> {
  _DialogRoute? route;
  bool busy = false;
  @override
  void initState() {
    super.initState();
    schedule();
  }

  @override
  void didUpdateWidget(PDialog old) {
    super.didUpdateWidget(old);
    schedule();
  }

  void schedule() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (!widget.open) {
        dismiss();
        return;
      }
      if (route != null) {
        route!.refresh();
        return;
      }
      final modal = _DialogRoute(this);
      route = modal;
      Navigator.of(context).push(modal);
    });
  }

  Future<void> close() async {
    final current = route;
    if (!mounted || current == null || busy || !widget.open) return;
    busy = true;
    try {
      bool allowed;
      try {
        allowed = await (widget.beforeClose?.call() ?? true);
      } catch (_) {
        return;
      }
      if (allowed && mounted && route == current && widget.open)
        widget.onOpenChange(false);
    } finally {
      if (route == current) busy = false;
    }
  }

  void dismiss() {
    final current = route;
    route = null;
    busy = false;
    if (current == null || !current.isActive) return;
    current.allow = true;
    if (current.isCurrent && !current.willHandlePopInternally) {
      current.navigator!.pop();
    } else {
      current.navigator!.removeRoute(current);
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      dismiss();
    });
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}

class _DialogRoute extends PopupRoute<void> {
  _DialogRoute(this.owner)
    : config = owner.widget,
      reduced = MediaQuery.disableAnimationsOf(owner.context),
      super(
        traversalEdgeBehavior: TraversalEdgeBehavior.closedLoop,
        requestFocus: true,
      );
  final _PDialogState owner;
  PDialog config;
  bool allow = false;
  final bool reduced;
  void refresh() {
    config = owner.widget;
    changedExternalState();
  }

  @override
  bool didPop(void result) {
    if (allow || willHandlePopInternally) return super.didPop(result);
    owner.close();
    return false;
  }

  @override
  bool get barrierDismissible => false;
  @override
  Color get barrierColor => Colors.transparent;
  @override
  String? get barrierLabel => null;
  @override
  Duration get transitionDuration =>
      reduced ? SakuraMotion.instant : SakuraMotion.overlay;
  @override
  Widget buildPage(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondary,
  ) => Actions(
    actions: {
      DismissIntent: CallbackAction<DismissIntent>(
        onInvoke: (_) {
          if (!isComposing) owner.close();
          return null;
        },
      ),
    },
    child: _Panel(dialog: config, close: owner.close, animation: animation),
  );
}

class _Panel extends StatefulWidget {
  const _Panel({
    required this.dialog,
    required this.close,
    required this.animation,
  });
  final PDialog dialog;
  final VoidCallback close;
  final Animation<double> animation;
  @override
  State<_Panel> createState() => _PanelState();
}

class _PanelState extends State<_Panel> {
  final actions = FocusNode(canRequestFocus: false);
  final body = FocusNode(canRequestFocus: false);
  final exit = FocusNode();
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      (actions.traversalDescendants.firstOrNull ??
              body.traversalDescendants.firstOrNull ??
              exit)
          .requestFocus();
    });
  }

  @override
  void dispose() {
    actions.dispose();
    body.dispose();
    exit.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final d = widget.dialog;
    final c = Sakura.of(context);
    final align = d.alignment;
    final dialog = align == Alignment.center;
    final side = align.x != 0;
    final progress = widget.animation.drive(
      CurveTween(curve: SakuraMotion.overlayCurve),
    );
    final panel = Container(
      width: dialog
          ? 480
          : side
          ? 420
          : double.infinity,
      height: side ? double.infinity : null,
      padding: EdgeInsets.all(
        MediaQuery.sizeOf(context).width < SakuraSize.tablet
            ? SakuraSpacing.lg
            : SakuraSpacing.xl,
      ),
      decoration: BoxDecoration(
        color: c.surfaceRaised,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(dialog ? SakuraRadius.lg : 0),
        boxShadow: const [
          BoxShadow(
            color: Color(0x29000000),
            offset: Offset(0, 8),
            blurRadius: 24,
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            spacing: SakuraSpacing.md,
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  namesRoute: true,
                  child: Text(
                    d.title,
                    style: TextStyle(
                      fontSize: SakuraTypography.component.size,
                      fontWeight: SakuraTypography.component.weight,
                    ),
                  ),
                ),
              ),
              PButton.icon(
                focusNode: exit,
                label: PuniyuLocalizations.of(context).t('common.close'),
                icon: const Icon(Icons.close),
                variant: PButtonVariant.ghost,
                onPressed: widget.close,
              ),
            ],
          ),
          const SizedBox(height: SakuraSpacing.lg),
          Flexible(
            fit: side ? FlexFit.tight : FlexFit.loose,
            child: SingleChildScrollView(
              child: Focus(
                focusNode: body,
                child:
                    d.builder?.call(widget.close) ??
                    d.child ??
                    const SizedBox.shrink(),
              ),
            ),
          ),
          if (d.footer != null) ...[
            const SizedBox(height: SakuraSpacing.xl),
            Focus(
              focusNode: actions,
              child: Align(
                alignment: Alignment.centerRight,
                child: d.footer!(widget.close),
              ),
            ),
          ],
        ],
      ),
    );
    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      child: Material(
        type: MaterialType.transparency,
        animationDuration: SakuraMotion.instant,
        textStyle: Sakura.textStyle(
          context,
          size: SakuraTypography.body.size,
          height: SakuraTypography.body.height,
        ).copyWith(color: c.foreground),
        child: Stack(
          fit: StackFit.expand,
          children: [
            FadeTransition(
              opacity: progress,
              child: ColoredBox(color: c.overlay),
            ),
            SafeArea(
              child: Padding(
                padding:
                    MediaQuery.viewInsetsOf(context) +
                    EdgeInsets.all(dialog ? SakuraSpacing.lg : 0),
                child: Align(
                  alignment: align,
                  child: dialog
                      ? FadeTransition(
                          opacity: progress,
                          child: AnimatedBuilder(
                            animation: progress,
                            builder: (_, child) => Transform.translate(
                              offset: Offset(0, 8 * (1 - progress.value)),
                              child: child,
                            ),
                            child: panel,
                          ),
                        )
                      : SlideTransition(
                          position: Tween(
                            begin: Offset(align.x, align.y),
                            end: Offset.zero,
                          ).animate(progress),
                          child: panel,
                        ),
                ),
              ),
            ),
            const Positioned(top: 0, left: 0, child: PToast()),
          ],
        ),
      ),
    );
  }
}
