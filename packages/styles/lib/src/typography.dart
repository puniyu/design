import 'package:material_ui/material_ui.dart';

abstract final class SakuraTypography {
  static const cjk = 'Noto Sans SC';
  static const cjkTc = 'Noto Sans TC';
  static const ja = 'Zen Maru Gothic';
  static const heading = 'Nunito';
  static const sans = 'Nunito Sans';
  static const mono = 'JetBrains Mono';
  static const labelWeight = FontWeight.w500;
  static const labelSize = 14.0;
  static const labelLineHeight = 1.4;

  static TextStyle textStyle(
    BuildContext context, {
    required double size,
    required double height,
  }) {
    final locale = Localizations.maybeLocaleOf(context);
    final fallback = switch (locale?.languageCode) {
      'ja' => ja,
      'zh'
          when locale?.scriptCode == 'Hant' ||
              const {'TW', 'HK', 'MO'}.contains(locale?.countryCode) =>
        cjkTc,
      _ => cjk,
    };
    return TextStyle(
      fontFamily: sans,
      fontFamilyFallback: [fallback],
      fontSize: size,
      fontWeight: labelWeight,
      height: height,
      letterSpacing: 0,
    );
  }
}
