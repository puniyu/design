import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'input.dart';

class PInputNumber extends StatelessWidget {
  const PInputNumber({
    super.key,
    required this.value,
    this.onChanged,
    this.onSubmitted,
    this.size = PSize.md,
    this.disabled = false,
    this.readOnly = false,
    this.invalid = false,
    this.placeholder,
    this.label,
    this.focusNode,
    this.min,
    this.max,
    this.step = 1,
  }) : assert(step > 0),
       assert(min == null || max == null || min <= max);
  final double? value, min, max;
  final double step;
  final ValueChanged<double?>? onChanged, onSubmitted;
  final PSize size;
  final bool disabled, readOnly, invalid;
  final String? placeholder, label;
  final FocusNode? focusNode;
  @override
  Widget build(BuildContext context) {
    double? parse(String text) {
      final n = double.tryParse(text);
      return n != null && n.isFinite ? n : null;
    }

    return PInput(
      value: value?.toString().replaceFirst(RegExp(r'\.0$'), '') ?? '',
      numeric: (min: min, max: max, step: step),
      onChanged: (text) => onChanged?.call(parse(text)),
      onSubmitted: onSubmitted == null
          ? null
          : (text) => onSubmitted!(parse(text)),
      size: size,
      disabled: disabled,
      readOnly: readOnly,
      invalid: invalid,
      placeholder: placeholder,
      label: label,
      focusNode: focusNode,
    );
  }
}
