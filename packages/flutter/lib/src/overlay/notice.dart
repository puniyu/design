import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import '../button.dart';

class TimedNotice extends StatefulWidget {
  const TimedNotice({
    super.key,
    required this.duration,
    required this.close,
    required this.label,
    required this.child,
    this.background,
    this.toast = false,
  });
  final Duration duration;
  final VoidCallback close;
  final String label;
  final Widget child;
  final Color? background;
  final bool toast;
  @override
  State<TimedNotice> createState() => _TimedNoticeState();
}

class _TimedNoticeState extends State<TimedNotice> {
  Timer? timer;
  late Duration remaining;
  late DateTime started;
  bool hovered = false, focused = false, closed = false;
  @override
  void initState() {
    super.initState();
    reset();
  }

  @override
  void didUpdateWidget(TimedNotice old) {
    super.didUpdateWidget(old);
    if (old.duration != widget.duration) reset();
  }

  void reset() {
    timer?.cancel();
    timer = null;
    remaining = widget.duration;
    sync();
  }

  void sync() {
    if (closed || widget.duration <= Duration.zero) return;
    if (hovered || focused) {
      if (timer != null) {
        timer!.cancel();
        timer = null;
        remaining -= DateTime.now().difference(started);
      }
      return;
    }
    if (timer == null) {
      started = DateTime.now();
      timer = Timer(remaining, close);
    }
  }

  void close() {
    if (closed) return;
    timer?.cancel();
    setState(() => closed = true);
    widget.close();
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (closed) return const SizedBox.shrink();
    final c = Sakura.of(context);
    return MouseRegion(
      onEnter: (_) {
        hovered = true;
        sync();
      },
      onExit: (_) {
        hovered = false;
        sync();
      },
      child: Focus(
        canRequestFocus: false,
        onFocusChange: (v) {
          focused = v;
          sync();
        },
        child: Container(
          constraints: BoxConstraints(maxWidth: widget.toast ? 420 : 360),
          padding: EdgeInsets.all(widget.toast ? 6 : 16),
          decoration: BoxDecoration(
            color: widget.background ?? c.surfaceRaised,
            borderRadius: BorderRadius.circular(widget.toast ? 8 : 12),
            border: Border.all(color: c.border),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1f000000),
                blurRadius: 12,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: DefaultTextStyle(
            style: Sakura.textStyle(
              context,
              size: 14,
              height: 1.5,
            ).copyWith(color: c.foreground),
            child: Row(
              mainAxisSize: widget.toast ? MainAxisSize.min : MainAxisSize.max,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                Flexible(
                  fit: widget.toast ? FlexFit.loose : FlexFit.tight,
                  child: widget.child,
                ),
                ConstrainedBox(
                  constraints: BoxConstraints(
                    minWidth: widget.toast ? 0 : 44,
                    minHeight: widget.toast ? 0 : 44,
                  ),
                  child: PButton.icon(
                    label: widget.label,
                    icon: const Icon(Icons.close),
                    variant: PButtonVariant.ghost,
                    size: widget.toast ? PSize.sm : PSize.md,
                    onPressed: close,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
