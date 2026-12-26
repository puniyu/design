import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PSpace extends StatelessWidget {
  const PSpace({
    super.key,
    required this.children,
    this.direction = Axis.horizontal,
    this.align = WrapCrossAlignment.center,
    this.gap = SakuraSpacing.sm,
    this.wrap = false,
  }) : assert(gap >= 0);

  final List<Widget> children;
  final Axis direction;
  final WrapCrossAlignment align;
  final double gap;
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    if (wrap) {
      return Wrap(
        direction: direction,
        spacing: gap,
        runSpacing: gap,
        crossAxisAlignment: align,
        children: children,
      );
    }
    return Flex(
      direction: direction,
      mainAxisSize: MainAxisSize.min,
      spacing: gap,
      crossAxisAlignment: switch (align) {
        WrapCrossAlignment.start => CrossAxisAlignment.start,
        WrapCrossAlignment.center => CrossAxisAlignment.center,
        WrapCrossAlignment.end => CrossAxisAlignment.end,
      },
      children: children,
    );
  }
}
