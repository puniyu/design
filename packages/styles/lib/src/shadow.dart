import 'package:material_ui/material_ui.dart';

abstract final class SakuraShadow {
  static const md = BoxShadow(
    color: Color.from(alpha: 0.12, red: 0, green: 0, blue: 0),
    offset: Offset(0, 4),
    blurRadius: 12,
  );
  static const lg = BoxShadow(
    color: Color.from(alpha: 0.18, red: 0, green: 0, blue: 0),
    offset: Offset(0, 12),
    blurRadius: 32,
  );
}
