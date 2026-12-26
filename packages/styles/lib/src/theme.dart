import 'package:material_ui/material_ui.dart';

import 'color.dart';
import 'motion.dart';
import 'radius.dart';
import 'typography.dart';

class Sakura extends SakuraColors {
  const Sakura(this.brightness);
  @override
  final Brightness brightness;
  factory Sakura.of(BuildContext context) =>
      Sakura(Theme.of(context).brightness);
  static const fast = SakuraMotion.fast;
  static const radius = BorderRadius.all(Radius.circular(SakuraRadius.md));

  static TextStyle textStyle(
    BuildContext context, {
    required double size,
    required double height,
  }) => SakuraTypography.textStyle(context, size: size, height: height);
}
