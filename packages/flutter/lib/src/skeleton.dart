import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PSkeleton extends StatelessWidget {
  const PSkeleton({
    super.key,
    this.lines = 1,
    this.circle = false,
    this.radius = SakuraRadius.sm,
  });
  final int lines;
  final bool circle;
  final double radius;
  @override
  Widget build(BuildContext context) {
    final color = Sakura.of(context).border;
    if (!circle && lines <= 0) return const SizedBox.shrink();
    final shape = circle
        ? Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: SakuraSpacing.sm,
            children: [
              for (var i = 0; i < lines; i++)
                FractionallySizedBox(
                  widthFactor: lines > 1 && i == lines - 1 ? 0.64 : 1,
                  child: Container(
                    height: 14,
                    decoration: BoxDecoration(
                      color: color,
                      borderRadius: BorderRadius.circular(radius),
                    ),
                  ),
                ),
            ],
          );
    return ExcludeSemantics(
      child: MediaQuery.disableAnimationsOf(context)
          ? shape
          : RepeatingAnimationBuilder(
              animatable: Tween<double>(begin: 1, end: 0.5),
              curve: Curves.easeInOut,
              repeatMode: RepeatMode.reverse,
              duration: const Duration(milliseconds: 800),
              builder: (context, value, child) =>
                  Opacity(opacity: value, child: child),
              child: shape,
            ),
    );
  }
}
