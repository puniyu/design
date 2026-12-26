import 'package:material_ui/material_ui.dart';

enum PSize {
  sm(28, 16),
  md(36, 20),
  lg(44, 24);

  const PSize(this.height, this.iconSize);
  final double height;
  final double iconSize;

  static bool isTouch(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 768 ||
      MediaQuery.navigationModeOf(context) == NavigationMode.directional ||
      switch (Theme.of(context).platform) {
        TargetPlatform.iOS ||
        TargetPlatform.android ||
        TargetPlatform.fuchsia => true,
        _ => false,
      };

  double heightOf(BuildContext context) =>
      isTouch(context) ? lg.height : height;
}
