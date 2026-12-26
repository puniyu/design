import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'option.dart';
import 'select/field.dart';

class PAutocomplete extends StatelessWidget {
  const PAutocomplete({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.placeholder,
    this.size = PSize.md,
    this.disabled = false,
  });
  final List<String> options;
  final String value;
  final ValueChanged<String> onChanged;
  final String? label, placeholder;
  final PSize size;
  final bool disabled;
  @override
  Widget build(BuildContext context) => SelectField<String>(
    options: [for (final item in options) POption(value: item, label: item)],
    selected: [value],
    label: label,
    placeholder: placeholder,
    size: size,
    disabled: disabled,
    searchable: true,
    input: value,
    onInput: onChanged,
    onPick: onChanged,
  );
}
