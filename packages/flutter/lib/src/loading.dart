import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'spinner.dart';

class PLoading extends StatelessWidget {
  const PLoading({
    super.key,
    required this.child,
    this.active = true,
    String? label,
  }) : _label = label;
  final Widget child;
  final bool active;
  final String? _label;
  String get label =>
      _label ?? PuniyuLocalizations.fallback.t('common.loading');

  @override
  Widget build(BuildContext context) => Stack(
    alignment: Alignment.center,
    children: [
      ExcludeFocus(
        excluding: active,
        child: ExcludeSemantics(
          excluding: active,
          child: AbsorbPointer(absorbing: active, child: child),
        ),
      ),
      if (active) ...[
        Positioned.fill(
          child: ColoredBox(
            color: Sakura.of(context).surface.withValues(alpha: .94),
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(SakuraSpacing.sm),
          child: PSpinner(label: _label),
        ),
      ],
    ],
  );
}
