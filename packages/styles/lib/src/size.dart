import 'package:material_ui/material_ui.dart';

enum PSize {
  sm(28, 16, 24, 6),
  md(36, 20, 28, 6),
  lg(44, 24, 32, 8);

  const PSize(
    this.height,
    this.iconSize,
    this.iconBackgroundSize,
    this.iconRadius,
  );
  final double height;
  final double iconSize;
  final double iconBackgroundSize;
  final double iconRadius;

  static bool isTouch(BuildContext context) =>
      MediaQuery.sizeOf(context).width < SakuraSize.tablet ||
      MediaQuery.navigationModeOf(context) == NavigationMode.directional ||
      switch (Theme.of(context).platform) {
        TargetPlatform.iOS ||
        TargetPlatform.android ||
        TargetPlatform.fuchsia => true,
        _ => false,
      };

  double heightOf(BuildContext context) =>
      isTouch(context) ? SakuraSize.touch : height;
}

abstract final class SakuraSize {
  static const touch = 44.0;
  static const tablet = 768.0;
  static const desktop = 1024.0;
}

abstract final class SakuraIcon {
  static const stroke = 2.0;
}

abstract final class SakuraLayer {
  static const content = 0;
  static const sticky = 10;
  static const menu = 20;
  static const tooltip = 30;
  static const mask = 40;
  static const modal = 50;
}
