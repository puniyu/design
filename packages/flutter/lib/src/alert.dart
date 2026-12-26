import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

enum PFeedbackStatus {
  info,
  success,
  warning,
  danger;

  Color foreground(Sakura c) => switch (this) {
    info => c.infoForeground,
    success => c.successForeground,
    warning => c.warningForeground,
    danger => c.dangerForeground,
  };
  Color background(Sakura c) => switch (this) {
    info => c.infoBackground,
    success => c.successBackground,
    warning => c.warningBackground,
    danger => c.dangerBackground,
  };
  Widget icon(Color color, double size) => CustomPaint(
    size: Size.square(size),
    painter: _FeedbackPainter(this, color),
  );
}

class _FeedbackPainter extends CustomPainter {
  const _FeedbackPainter(this.status, this.color);
  final PFeedbackStatus status;
  final Color color;
  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    if (status != PFeedbackStatus.warning)
      canvas.drawCircle(const Offset(12, 12), 10, paint);
    final path = Path();
    switch (status) {
      case PFeedbackStatus.info:
        path
          ..moveTo(12, 11)
          ..lineTo(12, 17)
          ..moveTo(12, 7)
          ..lineTo(12, 7.5);
      case PFeedbackStatus.success:
        path
          ..moveTo(7, 12)
          ..lineTo(10, 15)
          ..lineTo(17, 8);
      case PFeedbackStatus.warning:
        path
          ..moveTo(12, 3)
          ..lineTo(2, 21)
          ..lineTo(22, 21)
          ..close()
          ..moveTo(12, 10)
          ..lineTo(12, 14)
          ..moveTo(12, 17)
          ..lineTo(12, 17.5);
      case PFeedbackStatus.danger:
        path
          ..moveTo(9, 9)
          ..lineTo(15, 15)
          ..moveTo(15, 9)
          ..lineTo(9, 15);
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_FeedbackPainter old) =>
      old.status != status || old.color != color;
}

class PAlert extends StatelessWidget {
  const PAlert({
    super.key,
    this.type = PFeedbackStatus.info,
    required this.child,
  });
  final PFeedbackStatus type;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final color = type.foreground(c);
    return Semantics(
      container: true,

      role: type == PFeedbackStatus.danger
          ? SemanticsRole.alert
          : SemanticsRole.status,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: type.background(c),
          borderRadius: Sakura.radius,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 8,
          children: [
            type.icon(color, 20),
            Flexible(
              child: DefaultTextStyle(
                style: Sakura.textStyle(
                  context,
                  size: 14,
                  height: 1.5,
                ).copyWith(color: color, fontWeight: FontWeight.w400),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
