import 'package:material_ui/material_ui.dart';

import 'dialog.dart';

enum PDrawerSide { left, right, top, bottom }

class PDrawer extends PDialog {
  const PDrawer({
    super.key,
    required super.open,
    required super.onOpenChange,
    required super.title,
    super.beforeClose,
    super.child,
    super.builder,
    super.footer,
    this.side = PDrawerSide.right,
  });
  final PDrawerSide side;
  @override
  Alignment get alignment => switch (side) {
    PDrawerSide.left => Alignment.centerLeft,
    PDrawerSide.right => Alignment.centerRight,
    PDrawerSide.top => Alignment.topCenter,
    PDrawerSide.bottom => Alignment.bottomCenter,
  };
}
