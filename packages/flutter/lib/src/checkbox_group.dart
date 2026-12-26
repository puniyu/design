import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'option.dart';
import 'checkbox.dart';

class PCheckboxGroup<T> extends StatelessWidget {
  const PCheckboxGroup({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.size = PSize.md,
    this.disabled = false,
  });
  final List<POption<T>> items;
  final List<T> value;
  final ValueChanged<List<T>>? onChanged;
  final String? label;
  final PSize size;
  final bool disabled;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: Wrap(
      spacing: SakuraSpacing.lg,
      runSpacing: SakuraSpacing.xs,
      children: [
        for (final item in items)
          PCheckbox(
            key: ValueKey(item.value),
            value: value.contains(item.value),
            label: item.label,
            size: size,
            disabled: disabled || item.disabled || onChanged == null,
            onChanged: (checked) => onChanged?.call(
              checked
                  ? [...value, item.value]
                  : value.where((v) => v != item.value).toList(),
            ),
          ),
      ],
    ),
  );
}
