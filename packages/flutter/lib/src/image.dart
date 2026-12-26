import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';

class PImage extends StatefulWidget {
  const PImage({
    super.key,
    required this.src,
    required this.alt,
    this.preview = false,
    this.fallback,
  });
  final String src, alt;
  final bool preview;
  final Widget? fallback;
  static ImageProvider? provider(String src) {
    if (src.isEmpty) return null;
    if (!src.startsWith('data:')) return NetworkImage(src);
    try {
      final bytes = UriData.parse(src).contentAsBytes();
      return bytes.isEmpty ? null : MemoryImage(bytes);
    } on FormatException {
      return null;
    }
  }

  @override
  State<PImage> createState() => _PImageState();
}

class _PImageState extends State<PImage> {
  late ImageProvider? source = PImage.provider(widget.src);
  DialogRoute<void>? route;
  void close() {
    final current = route;
    route = null;
    if (current != null)
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (current.isActive) current.navigator?.removeRoute(current);
      });
  }

  @override
  void didUpdateWidget(PImage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.src != oldWidget.src) {
      source = PImage.provider(widget.src);
      close();
    } else if (!widget.preview || oldWidget.alt != widget.alt) {
      close();
    }
  }

  @override
  void dispose() {
    close();
    super.dispose();
  }

  void open() {
    if (route != null || source == null) return;
    final image = source!;
    final alt = widget.alt;
    late final DialogRoute<void> dialog;
    dialog = DialogRoute<void>(
      context: context,
      barrierColor: Sakura.of(context).overlay,
      builder: (context) {
        final c = Sakura.of(context);
        return Dialog(
          backgroundColor: c.surfaceRaised,
          insetPadding: const EdgeInsets.all(SakuraSpacing.lg),
          constraints: const BoxConstraints(maxWidth: 960),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(SakuraRadius.lg),
          ),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SakuraSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Semantics(
                        header: true,
                        child: Text(
                          alt.isEmpty
                              ? PuniyuLocalizations.of(context)
                                    .t('image.preview')
                              : alt,
                          style:
                              Sakura.textStyle(
                                context,
                                size: SakuraTypography.component.size,
                                height: SakuraTypography.component.height,
                              ).copyWith(
                                color: c.foreground,
                                fontWeight: SakuraTypography.component.weight,
                              ),
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: PuniyuLocalizations.of(context)
                          .t('common.close'),
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const CloseButtonIcon(),
                    ),
                  ],
                ),
                const SizedBox(height: SakuraSpacing.md),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    maxHeight: MediaQuery.sizeOf(context).height * .7,
                  ),
                  child: Image(
                    image: image,
                    width: double.infinity,
                    fit: BoxFit.contain,
                    semanticLabel: alt,
                    errorBuilder: (_, _, _) {
                      WidgetsBinding.instance.addPostFrameCallback((_) {
                        if (!mounted || route != dialog) return;
                        setState(() => source = null);
                        close();
                      });
                      return const SizedBox.shrink();
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
    route = dialog;
    Navigator.of(context, rootNavigator: true).push(dialog).whenComplete(() {
      if (route == dialog) route = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    Widget failure() => Semantics(
      role: SemanticsRole.status,
      child: DefaultTextStyle(
        style: SakuraTypography.body
            .of(context)
            .copyWith(color: c.foregroundSecondary),
        child:
            widget.fallback ??
            Text(
              widget.alt.isEmpty
                  ? PuniyuLocalizations.of(context).t('image.failed')
                  : PuniyuLocalizations.of(context)
                        .t('image.failedAlt', {'alt': widget.alt}),
            ),
      ),
    );
    if (source == null) return failure();
    return Image(
      image: source!,
      key: ValueKey(widget.src),
      semanticLabel: widget.alt,
      excludeFromSemantics: widget.preview || widget.alt.isEmpty,
      fit: BoxFit.contain,
      errorBuilder: (_, _, _) {
        close();
        return failure();
      },
      frameBuilder: (context, child, frame, sync) {
        final picture = ClipRRect(borderRadius: Sakura.radius, child: child);
        if (!widget.preview || frame == null) return picture;
        return Semantics(
          label: widget.alt.isEmpty
              ? PuniyuLocalizations.of(context).t('image.preview')
              : PuniyuLocalizations.of(context)
                    .t('image.previewAlt', {'alt': widget.alt}),
          child: TextButton(
            clipBehavior: Clip.none,
            onPressed: open,
            style: ButtonStyle(
              minimumSize: const WidgetStatePropertyAll(
                Size.square(SakuraSize.touch),
              ),
              padding: const WidgetStatePropertyAll(EdgeInsets.zero),
              mouseCursor: const WidgetStatePropertyAll(
                SystemMouseCursors.zoomIn,
              ),
              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
              foregroundBuilder: (context, states, content) => DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  borderRadius: Sakura.radius,
                  color: states.contains(WidgetState.pressed)
                      ? c.foreground.withValues(alpha: .16)
                      : states.contains(WidgetState.hovered)
                      ? c.foreground.withValues(alpha: .08)
                      : Colors.transparent,
                ),
                child: content,
              ),
              shape: const WidgetStatePropertyAll(
                RoundedRectangleBorder(borderRadius: Sakura.radius),
              ),
              backgroundBuilder: buttonFocusBuilder(c.focus),
            ),
            child: picture,
          ),
        );
      },
    );
  }
}
