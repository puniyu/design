import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PStatistic extends StatelessWidget {
  const PStatistic({
    super.key,
    required this.label,
    required this.value,
    this.locale,
    this.precision,
    this.renderValue,
  });
  final String label;
  final num value;
  final String? locale;
  final int? precision;
  final Widget Function(String formatted, num value)? renderValue;

  String _format(NumberFormat formatter) {
    final digits = precision?.clamp(0, 100);
    if (digits == null || !value.isFinite) return formatter.format(value);
    if (digits <= 15) {
      formatter
        ..minimumFractionDigits = digits
        ..maximumFractionDigits = digits;
      return formatter.format(value);
    }
    final parts = value.toString().replaceFirst('-', '').split('e');
    final mantissa = parts.first.split('.');
    final exponent = parts.length == 2 ? int.parse(parts.last) : 0;
    final scale =
        digits + exponent - (mantissa.length == 2 ? mantissa.last.length : 0);
    final coefficient = BigInt.parse(mantissa.join());
    final power = BigInt.from(10).pow(scale.abs());
    final scaled = scale >= 0
        ? coefficient * power
        : (coefficient + (power >> 1)) ~/ power;
    final fraction = (scaled % BigInt.from(10).pow(digits)).toString().padLeft(
      digits,
      '0',
    );
    final zero = formatter.symbols.ZERO_DIGIT.codeUnitAt(0);
    final localized = String.fromCharCodes(
      fraction.codeUnits.map((d) => d - 48 + zero),
    );
    final whole = value is int ? value : value.truncateToDouble();
    return '${formatter.format(whole)}${formatter.symbols.DECIMAL_SEP}$localized';
  }

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final formatter = NumberFormat.decimalPattern(
      locale ?? Localizations.maybeLocaleOf(context)?.toString(),
    );
    final formatted = _format(formatter);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          label,
          style: Sakura.textStyle(
            context,
            size: 14,
            height: 1.4,
          ).copyWith(color: c.foregroundSecondary),
        ),
        DefaultTextStyle(
          style: Sakura.textStyle(context, size: 24, height: 1.35).copyWith(
            fontFamily: 'Nunito',
            color: c.foreground,
            fontWeight: FontWeight.w600,
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
          child: renderValue?.call(formatted, value) ?? Text(formatted),
        ),
      ],
    );
  }
}
