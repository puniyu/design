import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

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
    label: PuniyuLocalizations.of(context).t('overlay.closeNotification'),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SakuraSpacing.md,
      children: [
        Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: SakuraSpacing.xs,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: SakuraTypography.component.size,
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
