import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'option.dart';
import 'select/field.dart';

class PTreeSelect<T> extends StatelessWidget {
  const PTreeSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label = '树形选择',
    this.placeholder,
    this.size = PSize.md,
    this.disabled = false,
  });
  final List<POption<T>> items;
  final T? value;
  final ValueChanged<T> onChanged;
  final String label;
  final String? placeholder;
  final PSize size;
  final bool disabled;
  @override
  Widget build(BuildContext context) => SelectField<T>(
    options: items,
    selected: [if (value != null) value as T],
    label: label,
    placeholder: placeholder,
    size: size,
    disabled: disabled,
    tree: true,
    onPick: onChanged,
  );
}
