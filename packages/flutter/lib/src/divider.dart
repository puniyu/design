import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PDivider extends StatelessWidget {
  const PDivider({super.key, this.orientation = Axis.horizontal});
  final Axis orientation;
  @override
  Widget build(BuildContext context) {
    final vertical = orientation == Axis.vertical;
    return Container(
      width: vertical ? 1 : double.infinity,
      height: vertical
          ? MediaQuery.textScalerOf(context).scale(
              DefaultTextStyle.of(context).style.fontSize ??
                  SakuraTypography.body.size,
            )
          : 1,
      color: Sakura.of(context).border,
    );
  }
}
