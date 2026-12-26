import 'dart:math' show pi;
import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PSpinner extends StatelessWidget {
  const PSpinner({super.key, String? label, this.size = PSize.md})
    : _label = label;
  final String? _label;
  String get label =>
      _label ?? PuniyuLocalizations.fallback.t('common.loading');
  final PSize size;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final loading = PuniyuLocalizations.of(context).t('common.loading');
    final label = _label ?? loading;
    final icon = CustomPaint(
      size: Size.square(size.iconSize),
      painter: _SpinnerPainter(c.focus),
    );
    return Semantics(
      container: true,
      liveRegion: true,
      role: SemanticsRole.loadingSpinner,
      label: label.isEmpty ? loading : label,
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: SakuraSpacing.sm,
        children: [
          MediaQuery.disableAnimationsOf(context)
              ? icon
              : RepeatingAnimationBuilder(
                  animatable: Tween<double>(begin: 0, end: 2 * pi),
                  duration: const Duration(milliseconds: 800),
                  builder: (context, value, child) =>
                      Transform.rotate(angle: value, child: child),
                  child: icon,
                ),
          if (label.isNotEmpty)
            Flexible(
              child: Text(
                label,
                style: SakuraTypography.body
                    .of(context)
                    .copyWith(color: c.foreground),
              ),
            ),
        ],
      ),
    );
  }
}

class _SpinnerPainter extends CustomPainter {
  const _SpinnerPainter(this.color);
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas.drawArc(
      Rect.fromCircle(center: size.center(Offset.zero), radius: 9 * scale),
      0,
      42 / 9,
      false,
      Paint()
        ..color = color
        ..strokeWidth = 3 * scale
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(_SpinnerPainter old) => old.color != color;
}
