import 'package:material_ui/material_ui.dart';

abstract class SakuraColors {
  const SakuraColors();
  Brightness get brightness;
  bool get _dark => brightness == Brightness.dark;
  Color get background =>
      _dark ? const Color(0xFF18181B) : const Color(0xFFFAFAFA);
  Color get foregroundMuted =>
      _dark ? const Color(0xFFA1A1AA) : const Color(0xFF71717A);
  Color get brandSubtle => const Color(0xFFFDF0F5);
  Color get brandSoft => const Color(0xFFF6C7D9);
  Color get link => accentForeground;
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
}
