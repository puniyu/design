import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'divider.dart';

class PCard extends StatelessWidget {
  const PCard({super.key, required this.child, this.header, this.footer});
  final Widget child;
  final Widget? header, footer;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    return Container(
      padding: const EdgeInsets.all(SakuraSpacing.lg),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(SakuraRadius.lg),
      ),
      child: DefaultTextStyle(
        style: SakuraTypography.body.of(context).copyWith(color: c.foreground),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null) ...[
              DefaultTextStyle.merge(
                style: TextStyle(
                  fontFamily: SakuraTypography.heading,
                  fontWeight: SakuraTypography.component.weight,
                ),
                child: header!,
              ),
              const SizedBox(height: SakuraSpacing.md),
            ],
            child,
            if (footer != null) ...[
              const SizedBox(height: SakuraSpacing.lg),
              const PDivider(),
              const SizedBox(height: SakuraSpacing.md),
              DefaultTextStyle.merge(
                style: TextStyle(color: c.foregroundSecondary),
                child: footer!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
