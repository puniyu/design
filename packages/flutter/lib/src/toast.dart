import 'dart:collection';

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'overlay/notice.dart';

enum PToastType { info, success, warning, danger }

typedef _Message = ({
  String message,
  PToastType type,
  Duration duration,
  Key key,
});
final _hosts = <_PToastState>[];
void toast(
  String message, {
  PToastType type = PToastType.info,
  Duration duration = const Duration(seconds: 3),
}) {
  for (final host in _hosts.reversed) {
    if (host.mounted && (ModalRoute.of(host.context)?.isCurrent ?? true)) {
      for (final other in _hosts) {
        if (other != host && other.queue.isNotEmpty) {
          other.portal.hide();
          other.queue.clear();
        }
      }
      host.show((
        message: message,
        type: type,
        duration: duration,
        key: UniqueKey(),
      ));
      return;
    }
  }
}

class PToast extends StatefulWidget {
  const PToast({super.key});
  @override
  State<PToast> createState() => _PToastState();
}

class _PToastState extends State<PToast> {
  final portal = OverlayPortalController();
  final queue = Queue<_Message>();
  @override
  void initState() {
    super.initState();
    _hosts.add(this);
  }

  @override
  void dispose() {
    _hosts.remove(this);
    super.dispose();
  }

  void show(_Message notice) {
    queue.add(notice);
    if (queue.length == 1) portal.show();
  }

  void dismiss(Key key) {
    if (!mounted || queue.isEmpty || queue.first.key != key) return;
    setState(queue.removeFirst);
    if (queue.isEmpty) portal.hide();
  }

  @override
  Widget build(BuildContext context) => OverlayPortal(
    controller: portal,
    overlayChildBuilder: (context) {
      final c = Sakura.of(context);
      final n = queue.first;
      final (bg, fg, icon, label) = switch (n.type) {
        PToastType.info => (
          c.infoBackground,
          c.infoForeground,
          Icons.info_outline,
          PuniyuLocalizations.of(context).t('overlay.info'),
        ),
        PToastType.success => (
          c.successBackground,
          c.successForeground,
          Icons.check_circle_outline,
          PuniyuLocalizations.of(context).t('overlay.success'),
        ),
        PToastType.warning => (
          c.warningBackground,
          c.warningForeground,
          Icons.warning_amber,
          PuniyuLocalizations.of(context).t('overlay.warning'),
        ),
        PToastType.danger => (
          c.dangerBackground,
          c.dangerForeground,
          Icons.error_outline,
          PuniyuLocalizations.of(context).t('overlay.error'),
        ),
      };
      return Positioned(
        top: MediaQuery.paddingOf(context).top + SakuraSpacing.lg,
        left: SakuraSpacing.lg,
        right: SakuraSpacing.lg,
        child: Center(
          child: TimedNotice(
            key: n.key,
            duration: n.duration,
            close: () => dismiss(n.key),
            label: PuniyuLocalizations.of(context).t('overlay.closeToast'),
            background: bg,
            toast: true,
            child: Semantics(
              liveRegion: true,
              label: label,
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: SakuraSpacing.sm,
                  children: [
                    Icon(icon, color: fg, size: PSize.md.iconSize),
                    Flexible(
                      child: Text(n.message, style: TextStyle(color: fg)),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    },
    child: const SizedBox.shrink(),
  );
}
