import 'package:material_ui/material_ui.dart';

abstract final class SakuraMotion {
  static const instant = Duration.zero;
  static const fast = Duration(milliseconds: 120);
  static const fastCurve = Cubic(0.2, 0, 0, 1);
  static const normal = Duration(milliseconds: 180);
  static const normalCurve = Cubic(0.4, 0, 0.2, 1);
  static const overlay = Duration(milliseconds: 240);
  static const overlayCurve = Cubic(0.4, 0, 0.2, 1);
}
