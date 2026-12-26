import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

enum PTypographyVariant { body, reading, display, h1, h2, h3, h4 }

class PTypography extends StatelessWidget {
  const PTypography(
    this.text, {
    super.key,
    this.variant = PTypographyVariant.body,
  });
  final String text;
  final PTypographyVariant variant;

  @override
  Widget build(BuildContext context) {
    final style = switch (variant) {
      PTypographyVariant.body => SakuraTypography.body,
      PTypographyVariant.reading => SakuraTypography.reading,
      PTypographyVariant.display => SakuraTypography.display,
      PTypographyVariant.h1 => SakuraTypography.title,
      PTypographyVariant.h2 => SakuraTypography.page,
      PTypographyVariant.h3 => SakuraTypography.section,
      PTypographyVariant.h4 => SakuraTypography.component,
    };
    final level = switch (variant) {
      PTypographyVariant.display || PTypographyVariant.h1 => 1,
      PTypographyVariant.h2 => 2,
      PTypographyVariant.h3 => 3,
      PTypographyVariant.h4 => 4,
      _ => 0,
    };
    final content = SelectionArea(
      child: Text(
        text,
        style: style
            .of(context, latin: text.codeUnits.every((c) => c < 128))
            .copyWith(color: Sakura.of(context).foreground),
      ),
    );
    return level == 0
        ? content
        : Semantics(header: true, headingLevel: level, child: content);
  }
}
