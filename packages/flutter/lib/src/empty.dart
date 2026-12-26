import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PEmpty extends StatelessWidget {
  const PEmpty({super.key, String? message, this.child, this.action})
    : _message = message;
  final String? _message;
  String get message =>
      _message ?? PuniyuLocalizations.fallback.t('common.empty');
  final Widget? child, action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: SakuraSpacing.lg,
      vertical: SakuraSpacing.xl,
    ),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: SakuraSpacing.md,
      children: [
        DefaultTextStyle(
          textAlign: TextAlign.center,
          style: SakuraTypography.body
              .of(context)
              .copyWith(color: Sakura.of(context).foregroundSecondary),
          child:
              child ??
              Text(
                _message ?? PuniyuLocalizations.of(context).t('common.empty'),
              ),
        ),
        ?action,
      ],
    ),
  );
}
