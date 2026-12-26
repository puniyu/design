import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'alert.dart';

class PResult extends StatelessWidget {
  const PResult({
    super.key,
    required this.title,
    this.status = PFeedbackStatus.info,
    this.message,
    this.child,
    this.actions = const [],
  });
  final String title;
  final PFeedbackStatus status;
  final String? message;
  final Widget? child;
  final List<Widget> actions;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: SakuraSpacing.lg,
        vertical: SakuraSpacing.xl,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: SakuraSpacing.lg,
        children: [
          Semantics(
            container: true,

            role: SemanticsRole.status,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                status.icon(status.foreground(c), 48),
                const SizedBox(height: SakuraSpacing.md),
                Semantics(
                  header: true,
                  headingLevel: 2,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style:
                        Sakura.textStyle(
                          context,
                          size: SakuraTypography.section.size,
                          height: SakuraTypography.section.height,
                        ).copyWith(
                          color: c.foreground,
                          fontWeight: SakuraTypography.section.weight,
                        ),
                  ),
                ),
                const SizedBox(height: SakuraSpacing.xs),
                if (child != null || message != null)
                  DefaultTextStyle(
                    textAlign: TextAlign.center,
                    style: SakuraTypography.body
                        .of(context)
                        .copyWith(color: c.foregroundSecondary),
                    child: child ?? Text(message!),
                  ),
              ],
            ),
          ),
          if (actions.isNotEmpty)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: SakuraSpacing.sm,
              runSpacing: SakuraSpacing.sm,
              children: actions,
            ),
        ],
      ),
    );
  }
}
