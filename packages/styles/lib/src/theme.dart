import 'package:material_ui/material_ui.dart';

import 'color.dart';
import 'motion.dart';
import 'radius.dart';
import 'typography.dart';

class Sakura extends SakuraColors {
  const Sakura(this.brightness, {this.brand});
  @override
  final Brightness brightness;
  final SakuraBrand? brand;

  factory Sakura.of(BuildContext context) => Sakura(
    Theme.of(context).brightness,
    brand: context.dependOnInheritedWidgetOfExactType<SakuraBrand>(),
  );

  @override
  Color get primary => brand?.primary ?? super.primary;
  @override
  Color get primaryForeground =>
      brand?.primaryForeground ?? super.primaryForeground;
  @override
  Color get primaryHover => brand?.primaryHover ?? super.primaryHover;
  @override
  Color get primaryActive => brand?.primaryActive ?? super.primaryActive;
  @override
  Color get brandSubtle => brand?.brandSubtle ?? super.brandSubtle;
  @override
  Color get brandSoft => brand?.brandSoft ?? super.brandSoft;

  static const fast = SakuraMotion.fast;
  static const radius = BorderRadius.all(Radius.circular(SakuraRadius.md));

  static TextStyle textStyle(
    BuildContext context, {
    required double size,
    required double height,
  }) => SakuraTypography.textStyle(context, size: size, height: height);
}

class SakuraBrand extends InheritedWidget {
  const SakuraBrand({
    super.key,
    required super.child,
    this.primary,
    this.primaryForeground,
    this.primaryHover,
    this.primaryActive,
    this.brandSubtle,
    this.brandSoft,
  });

  factory SakuraBrand.fromPrimary({
    Key? key,
    required Widget child,
    required Color primary,
    Color? primaryForeground,
    Color? primaryHover,
    Color? primaryActive,
    Color? brandSubtle,
    Color? brandSoft,
  }) {
    if (primary.a != 1)
      throw ArgumentError.value(primary, 'primary', 'Expected an opaque color');
    final rgb = primary.toARGB32();
    final seed = Color(rgb);
    final luminance = seed.computeLuminance() + 0.05;
    final light = luminance * luminance >= 0.0525;
    final foreground =
        primaryForeground ?? Color(light ? 0xff000000 : 0xffffffff);
    final target = light ? 255 : 0;
    Color mix(int to, int percent) {
      int channel(int shift) =>
          (((rgb >> shift) & 255) * (100 - percent) + to * percent + 50) ~/ 100;
      return Color.fromARGB(255, channel(16), channel(8), channel(0));
    }

    return SakuraBrand(
      key: key,
      child: child,
      primary: seed,
      primaryForeground: foreground,
      primaryHover: primaryHover ?? mix(target, 8),
      primaryActive: primaryActive ?? mix(target, 16),
      brandSubtle: brandSubtle ?? mix(255, 90),
      brandSoft: brandSoft ?? mix(255, 70),
    );
  }

  final Color? primary;
  final Color? primaryForeground;
  final Color? primaryHover;
  final Color? primaryActive;
  final Color? brandSubtle;
  final Color? brandSoft;

  @override
  bool updateShouldNotify(SakuraBrand oldWidget) =>
      primary != oldWidget.primary ||
      primaryForeground != oldWidget.primaryForeground ||
      primaryHover != oldWidget.primaryHover ||
      primaryActive != oldWidget.primaryActive ||
      brandSubtle != oldWidget.brandSubtle ||
      brandSoft != oldWidget.brandSoft;
}
