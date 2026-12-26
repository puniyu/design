import 'package:intl/intl.dart';
import 'package:intl/locale.dart' as intl;
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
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
    if (!value.isFinite) return formatter.format(value);
    final digits = precision?.clamp(0, 100) ?? 3;
    final parts = value.toString().replaceFirst(RegExp(r'^-'), '').split('e');
    final mantissa = parts.first.split('.');
    final exponent = parts.length == 2 ? int.parse(parts.last) : 0;
    final scale =
        digits + exponent - (mantissa.length == 2 ? mantissa.last.length : 0);
    final coefficient = BigInt.parse(mantissa.join());
    final power = BigInt.from(10).pow(scale.abs());
    final scaled = scale >= 0
        ? coefficient * power
        : (coefficient + (power >> 1)) ~/ power;
    final number = scaled.toString().padLeft(digits + 1, '0');
    final split = number.length - digits;
    var fraction = number.substring(split);
    if (precision == null) fraction = fraction.replaceFirst(RegExp(r'0+$'), '');
    final symbols = formatter.symbols;
    final groups = symbols.DECIMAL_PATTERN
        .split(';')
        .first
        .split('.')
        .first
        .split(',');
    final primary = groups.last.length;
    final secondary = groups.length > 2
        ? groups[groups.length - 2].length
        : primary;
    final skipGroup =
        split == 4 &&
        const {
          'es',
          'es_ES',
          'it',
          'it_IT',
          'it_CH',
          'pl',
          'pl_PL',
          'pt_PT',
        }.contains(formatter.locale);
    final zero = symbols.ZERO_DIGIT.codeUnitAt(0);
    final result = StringBuffer();
    if (value.isNegative) result.write(symbols.MINUS_SIGN);
    for (var i = 0; i < split + fraction.length; i++) {
      if (i == split) {
        result.write(symbols.DECIMAL_SEP);
      } else if (!skipGroup &&
          i > 0 &&
          groups.length > 1 &&
          split - i >= primary &&
          (split - i - primary) % secondary == 0) {
        result.write(symbols.GROUP_SEP);
      }
      result.writeCharCode(zero + number.codeUnitAt(i) - 48);
    }
    return result.toString();
  }

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final defaultLocale = PuniyuLocalizations.of(context).locale;
    final requested = locale?.replaceAll('_', '-');
    final valid =
        requested != null &&
        intl.Locale.tryParse(requested) != null &&
        (requested.split('-').last.length > 1 ||
            requested.toLowerCase().contains('-x-'));
    final formatter = NumberFormat.decimalPattern(
      Intl.verifiedLocale(
        valid ? requested : defaultLocale,
        NumberFormat.localeExists,
        onFailure: (_) => defaultLocale,
      ),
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
