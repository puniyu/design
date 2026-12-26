import 'package:material_ui/material_ui.dart';

import 'overlay/notice.dart';

class PNotification extends StatelessWidget {
  const PNotification({
    super.key,
    required this.title,
    this.duration = Duration.zero,
    this.onClose,
    this.child,
    this.action,
  });
  final String title;
  final Duration duration;
  final VoidCallback? onClose;
  final Widget? child, action;
  @override
  Widget build(BuildContext context) => TimedNotice(
    duration: duration,
    close: () => onClose?.call(),
    label: '关闭通知',
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 12,
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              ?child,
            ],
          ),
        ),
        ?action,
      ],
    ),
  );
}
