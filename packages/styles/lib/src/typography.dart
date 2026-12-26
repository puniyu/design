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

  static const display = SakuraText(heading, FontWeight.w600, 48, 1.15, -0.05);
  static const title = SakuraText(heading, FontWeight.w600, 32, 1.25, -0.025);
  static const page = SakuraText(heading, FontWeight.w600, 24, 1.35, -0.01);
  static const section = SakuraText(heading, FontWeight.w600, 20, 1.4);
  static const component = SakuraText(heading, FontWeight.w600, 16, 1.5);
  static const reading = SakuraText(sans, FontWeight.w400, 16, 1.65);
  static const body = SakuraText(sans, FontWeight.w400, 14, 1.5);
  static const compact = SakuraText(sans, FontWeight.w400, 13, 1.5);
  static const label = SakuraText(
    sans,
    labelWeight,
    labelSize,
    labelLineHeight,
  );
  static const smallLabel = SakuraText(sans, FontWeight.w500, 12, 1.5);
  static const caption = SakuraText(sans, FontWeight.w400, 12, 1.5);
  static const code = SakuraText(mono, FontWeight.w400, 13, 1.6);

  static TextStyle textStyle(
    BuildContext context, {
    required double size,
    required double height,
  }) => SakuraText(sans, labelWeight, size, height).of(context);
}

class SakuraText {
  const SakuraText(
    this.family,
    this.weight,
    this.size,
    this.height, [
    this.trackingEm = 0,
  ]);

  final String family;
  final FontWeight weight;
  final double size;
  final double height;
  final double trackingEm;

  TextStyle of(BuildContext context, {bool latin = false}) {
    final locale = Localizations.maybeLocaleOf(context);
    final fallback = switch (locale?.languageCode) {
      'ja' => SakuraTypography.ja,
      'zh'
          when locale?.scriptCode == 'Hant' ||
              const {'TW', 'HK', 'MO'}.contains(locale?.countryCode) =>
        SakuraTypography.cjkTc,
      _ => SakuraTypography.cjk,
    };
    return TextStyle(
      fontFamily: family,
      fontFamilyFallback: [fallback],
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: latin ? size * trackingEm : 0,
    );
  }
}
