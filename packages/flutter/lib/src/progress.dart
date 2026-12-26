import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PProgress extends StatelessWidget {
  const PProgress({
    super.key,
    this.value = 0,
    this.indeterminate = false,
    this.label,
  });
  final num value;
  final bool indeterminate;
  final String? label;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final reduced = MediaQuery.disableAnimationsOf(context);
    final status = label?.isNotEmpty == true
        ? label!
        : indeterminate
        ? PuniyuLocalizations.of(context).t('display.processing')
        : PuniyuLocalizations.of(context).t('display.progress');
    final percent = value.isNaN ? 0.0 : value.clamp(0, 100).toDouble();
    final text = indeterminate
        ? status
        : '${percent % 1 == 0 ? percent.toInt() : percent}%';
    final fill = DecoratedBox(
      decoration: BoxDecoration(color: c.focus, borderRadius: Sakura.radius),
    );
    Widget bar(double width, [double x = -1]) => FractionallySizedBox(
      widthFactor: width,
      alignment: Alignment(x, 0),
      child: fill,
    );
    final track = SizedBox(
      height: 8,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.surfaceMuted,
          borderRadius: Sakura.radius,
          border: Border.all(color: c.borderControl),
        ),
        child: indeterminate
            ? reduced
                  ? bar(.4, 0)
                  : RepeatingAnimationBuilder(
                      animatable: Tween<double>(begin: -1, end: 1),
                      curve: Curves.easeInOut,
                      repeatMode: RepeatMode.reverse,
                      duration: const Duration(milliseconds: 1200),
                      builder: (context, x, _) => bar(.4, x),
                    )
            : reduced
            ? bar(percent / 100)
            : TweenAnimationBuilder(
                tween: Tween<double>(end: percent / 100),
                duration: const Duration(milliseconds: 180),
                curve: Curves.fastOutSlowIn,
                builder: (context, width, _) => bar(width),
              ),
      ),
    );
    return Semantics(
      container: true,
      role: indeterminate
          ? SemanticsRole.loadingSpinner
          : SemanticsRole.progressBar,
      minValue: indeterminate ? null : '0',
      maxValue: indeterminate ? null : '100',
      label: status,
      value: indeterminate ? null : text,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          spacing: 12,
          children: [
            Expanded(child: track),
            ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: (constraints.maxWidth - 44).clamp(0, double.infinity),
              ),
              child: Text(
                text,
                style: Sakura.textStyle(context, size: 14, height: 1.5)
                    .copyWith(
                      color: c.foreground,
                      fontWeight: FontWeight.w400,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
