import 'package:material_ui/material_ui.dart';

enum PSize {
  sm(28, 16),
  md(36, 20),
  lg(44, 24);

  const PSize(this.height, this.iconSize);
  final double height;
  final double iconSize;

  static bool isTouch(BuildContext context) =>
      MediaQuery.sizeOf(context).width < 768 ||
      MediaQuery.navigationModeOf(context) == NavigationMode.directional ||
      switch (Theme.of(context).platform) {
        TargetPlatform.iOS ||
        TargetPlatform.android ||
        TargetPlatform.fuchsia => true,
        _ => false,
      };

  double heightOf(BuildContext context) =>
      isTouch(context) ? lg.height : height;
}

class Sakura {
  const Sakura(this.brightness);
  final Brightness brightness;
  factory Sakura.of(BuildContext context) =>
      Sakura(Theme.of(context).brightness);
  bool get _dark => brightness == Brightness.dark;
  static const fast = Duration(milliseconds: 120);
  static const radius = BorderRadius.all(Radius.circular(8));

  Color get primary => const Color(0xFFF2A7C3);
  Color get primaryForeground => const Color(0xFF38232D);
  Color get primaryHover => const Color(0xFFED97B8);
  Color get primaryActive => const Color(0xFFE58AAF);
  Color get surface =>
      _dark ? const Color(0xFF222225) : const Color(0xFFFFFFFF);
  Color get surfaceRaised =>
      _dark ? const Color(0xFF29292D) : const Color(0xFFFFFFFF);
  Color get surfaceMuted =>
      _dark ? const Color(0xFF27272A) : const Color(0xFFF4F4F5);
  Color get border => _dark ? const Color(0xFF36363B) : const Color(0xFFE4E4E7);
  Color get overlay =>
      _dark ? const Color(0x99000000) : const Color(0x6618181B);
  Color get accentBackground =>
      _dark ? const Color(0xFF332830) : const Color(0xFFFDF0F5);
  Color get accentForeground =>
      _dark ? const Color(0xFFF2A7C3) : const Color(0xFF98506D);
  Color get infoBackground =>
      _dark ? const Color(0xFF25334A) : const Color(0xFFEEF4FF);
  Color get infoForeground =>
      _dark ? const Color(0xFFA5C7FF) : const Color(0xFF295DAD);
  Color get successBackground =>
      _dark ? const Color(0xFF20352A) : const Color(0xFFEDF8F1);
  Color get successForeground =>
      _dark ? const Color(0xFF83D8A5) : const Color(0xFF23734C);
  Color get warningBackground =>
      _dark ? const Color(0xFF382F21) : const Color(0xFFFFF6E5);
  Color get warningForeground =>
      _dark ? const Color(0xFFF5CA79) : const Color(0xFF85550D);
  Color get surfaceHover =>
      _dark ? const Color(0xFF2D2D31) : const Color(0xFFF0F0F2);
  Color get surfaceActive =>
      _dark ? const Color(0xFF36363B) : const Color(0xFFE8E8EB);
  Color get borderControl =>
      _dark ? const Color(0xFF777780) : const Color(0xFF888891);
  Color get foreground =>
      _dark ? const Color(0xFFF4F4F5) : const Color(0xFF242428);
  Color get foregroundSecondary =>
      _dark ? const Color(0xFFC4C4CC) : const Color(0xFF62626C);
  Color get focus => _dark ? const Color(0xFFF2A7C3) : const Color(0xFFA34F72);
  Color get disabledBackground =>
      _dark ? const Color(0xFF2D2D31) : const Color(0xFFF0F0F2);
  Color get disabledForeground =>
      _dark ? const Color(0xFF71717A) : const Color(0xFFA1A1AA);
  Color get dangerBackground =>
      _dark ? const Color(0xFF40282E) : const Color(0xFFFFF0F1);
  Color get dangerForeground =>
      _dark ? const Color(0xFFFFA0AD) : const Color(0xFFB42338);
  Color get checkedBorder => _dark ? primary : primaryForeground;

  static TextStyle textStyle(
    BuildContext context, {
    required double size,
    required double height,
  }) {
    final locale = Localizations.maybeLocaleOf(context);
    final cjk = switch (locale?.languageCode) {
      'ja' => 'Zen Maru Gothic',
      'zh'
          when locale?.scriptCode == 'Hant' ||
              const {'TW', 'HK', 'MO'}.contains(locale?.countryCode) =>
        'Noto Sans TC',
      _ => 'Noto Sans SC',
    };
    return TextStyle(
      fontFamily: 'Nunito Sans',
      fontFamilyFallback: [cjk],
      fontSize: size,
      fontWeight: FontWeight.w500,
      height: height,
      letterSpacing: 0,
    );
  }
}
