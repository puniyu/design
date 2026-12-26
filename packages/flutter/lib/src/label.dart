import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

enum PLabelVariant { neutral, accent, info, success, warning, danger }

class PBadge extends StatelessWidget {
  const PBadge(this.text, {super.key, this.variant = PLabelVariant.accent});
  final String text;
  final PLabelVariant variant;

  @override
  Widget build(BuildContext context) => _Label(text, variant, badge: true);
}

class PTag extends StatelessWidget {
  const PTag(this.text, {super.key, this.variant = PLabelVariant.neutral});
  final String text;
  final PLabelVariant variant;

  @override
  Widget build(BuildContext context) => _Label(text, variant, badge: false);
}

class _Label extends StatelessWidget {
  const _Label(this.text, this.variant, {required this.badge});
  final String text;
  final PLabelVariant variant;
  final bool badge;

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final (bg, fg) = switch (variant) {
      PLabelVariant.neutral => (c.surfaceMuted, c.foregroundSecondary),
      PLabelVariant.accent => (c.accentBackground, c.accentForeground),
      PLabelVariant.info => (c.infoBackground, c.infoForeground),
      PLabelVariant.success => (c.successBackground, c.successForeground),
      PLabelVariant.warning => (c.warningBackground, c.warningForeground),
      PLabelVariant.danger => (c.dangerBackground, c.dangerForeground),
    };
    return Container(
      constraints: badge ? const BoxConstraints(minWidth: 20) : null,
      padding: badge
          ? const EdgeInsets.symmetric(horizontal: 6, vertical: 1)
          : const EdgeInsets.symmetric(
              horizontal: SakuraSpacing.sm,
              vertical: 2,
            ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(badge ? 999 : SakuraRadius.sm),
      ),
      child: Text(
        text,
        textAlign: badge ? TextAlign.center : TextAlign.start,
        style: SakuraTypography.smallLabel
            .of(context)
            .copyWith(
              color: fg,
              fontFeatures: badge ? const [FontFeature.tabularFigures()] : null,
            ),
      ),
    );
  }
}
