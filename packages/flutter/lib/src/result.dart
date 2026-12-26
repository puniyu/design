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
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: 16,
        children: [
          Semantics(
            container: true,

            role: SemanticsRole.status,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                status.icon(status.foreground(c), 48),
                const SizedBox(height: 12),
                Semantics(
                  header: true,
                  headingLevel: 2,
                  child: Text(
                    title,
                    textAlign: TextAlign.center,
                    style: Sakura.textStyle(context, size: 20, height: 1.4)
                        .copyWith(
                          color: c.foreground,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
                const SizedBox(height: 4),
                if (child != null || message != null)
                  DefaultTextStyle(
                    textAlign: TextAlign.center,
                    style: Sakura.textStyle(context, size: 14, height: 1.5)
                        .copyWith(
                          color: c.foregroundSecondary,
                          fontWeight: FontWeight.w400,
                        ),
                    child: child ?? Text(message!),
                  ),
              ],
            ),
          ),
          if (actions.isNotEmpty)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: actions,
            ),
        ],
      ),
    );
  }
}
