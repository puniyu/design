import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'option.dart';
import 'select/field.dart';

class PSelect<T> extends StatelessWidget {
  const PSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.placeholder,
    this.size = PSize.md,
    this.disabled = false,
    this.searchable = false,
  }) : values = null,
       onMultipleChanged = null;
  const PSelect.multiple({
    super.key,
    required this.options,
    required List<T> value,
    required ValueChanged<List<T>> onChanged,
    this.label,
    this.placeholder,
    this.size = PSize.md,
    this.disabled = false,
    this.searchable = false,
  }) : values = value,
       onMultipleChanged = onChanged,
       value = null,
       onChanged = null;
  final List<POption<T>> options;
  final T? value;
  final List<T>? values;
  final ValueChanged<T>? onChanged;
  final ValueChanged<List<T>>? onMultipleChanged;
  final String? label, placeholder;
  final PSize size;
  final bool disabled, searchable;
  @override
  Widget build(BuildContext context) {
    final multiple = values != null;
    return SelectField<T>(
      options: options,
      selected: values ?? [if (value != null) value as T],
      label: label,
      placeholder: placeholder,
      size: size,
      disabled: disabled,
      searchable: searchable,
      onClear: multiple ? () => onMultipleChanged!([]) : null,
      onPick: (next) {
        if (!multiple) {
          onChanged!(next);
          return;
        }
        final updated = values!.toSet();
        if (!updated.remove(next)) updated.add(next);
        onMultipleChanged!(updated.toList());
      },
    );
  }
}
