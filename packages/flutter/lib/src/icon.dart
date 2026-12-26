import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PIcon extends StatelessWidget {
  const PIcon({
    super.key,
    this.name = 'check',
    this.label,
    this.size = PSize.md,
    this.child,
  });
  final String name;
  final String? label;
  final PSize size;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final title = label?.trim();
    final image = SizedBox.square(
      dimension: size.iconSize,
      child:
          child ??
          CustomPaint(
            painter: _IconPainter(
              name,
              DefaultTextStyle.of(context).style.color ??
                  Sakura.of(context).foreground,
            ),
          ),
    );
    if (title == null || title.isEmpty) return ExcludeSemantics(child: image);
    return Semantics(
      image: true,
      label: title,
      excludeSemantics: true,
      child: image,
    );
  }
}

class _IconPainter extends CustomPainter {
  const _IconPainter(this.name, this.color);
  final String name;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    switch (name) {
      case 'plus':
        path
          ..moveTo(4, 12)
          ..lineTo(20, 12)
          ..moveTo(12, 4)
          ..lineTo(12, 20);
      case 'arrow':
        path
          ..moveTo(4, 12)
          ..lineTo(20, 12)
          ..moveTo(13, 5)
          ..lineTo(20, 12)
          ..lineTo(13, 19);
      case 'external':
        path
          ..moveTo(9, 5)
          ..lineTo(4, 5)
          ..lineTo(4, 20)
          ..lineTo(19, 20)
          ..lineTo(19, 15)
          ..moveTo(10, 14)
          ..lineTo(20, 4)
          ..moveTo(12, 4)
          ..lineTo(20, 4)
          ..lineTo(20, 12);
      default:
        path
          ..moveTo(4, 12)
          ..lineTo(10, 18)
          ..lineTo(20, 6);
    }
    canvas.save();
    canvas.scale(size.width / 24);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..strokeWidth = SakuraIcon.stroke
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeCap = StrokeCap.round,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_IconPainter old) =>
      old.name != name || old.color != color;
}
