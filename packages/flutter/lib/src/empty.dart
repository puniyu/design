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
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        DefaultTextStyle(
          textAlign: TextAlign.center,
          style: Sakura.textStyle(context, size: 14, height: 1.5).copyWith(
            color: Sakura.of(context).foregroundSecondary,
            fontWeight: FontWeight.w400,
          ),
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
