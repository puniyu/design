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
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: c.surface,
        border: Border.all(color: c.border),
        borderRadius: BorderRadius.circular(12),
      ),
      child: DefaultTextStyle(
        style: Sakura.textStyle(
          context,
          size: 14,
          height: 1.5,
        ).copyWith(color: c.foreground, fontWeight: FontWeight.w400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (header != null) ...[
              DefaultTextStyle.merge(
                style: const TextStyle(
                  fontFamily: 'Nunito',
                  fontWeight: FontWeight.w600,
                ),
                child: header!,
              ),
              const SizedBox(height: 12),
            ],
            child,
            if (footer != null) ...[
              const SizedBox(height: 16),
              const PDivider(),
              const SizedBox(height: 12),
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
