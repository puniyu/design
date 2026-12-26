import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'option.dart';
import 'radio_group.dart';

class PSegmented<T> extends StatelessWidget {
  const PSegmented({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.size = PSize.md,
    this.disabled = false,
  });
  final List<POption<T>> items;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? label;
  final PSize size;
  final bool disabled;

  @override
  Widget build(BuildContext context) => PRadioGroup<T>(
    items: items,
    value: value,
    onChanged: onChanged,
    label: label,
    size: size,
    disabled: disabled,
    segmented: true,
  );
}
