import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PEmpty extends StatelessWidget {
  const PEmpty({super.key, this.message = '暂无数据', this.child, this.action});
  final String message;
  final Widget? child, action;
  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 12,
      children: [
        DefaultTextStyle(
          textAlign: TextAlign.center,
          style: Sakura.textStyle(context, size: 14, height: 1.5).copyWith(
            color: Sakura.of(context).foregroundSecondary,
            fontWeight: FontWeight.w400,
          ),
          child: child ?? Text(message),
        ),
        ?action,
      ],
    ),
  );
}
