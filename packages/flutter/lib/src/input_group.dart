import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'input.dart';

class PInputGroup extends StatelessWidget {
  const PInputGroup({
    super.key,
    required this.label,
    this.value,
    this.onChanged,
    this.onSubmitted,
    this.size = PSize.md,
    this.prepend,
    this.append,
  });

  final String label;
  final String? value;
  final ValueChanged<String>? onChanged, onSubmitted;
  final PSize size;
  final Widget? prepend, append;

  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    child: PInput(
      label: label,
      value: value,
      onChanged: onChanged,
      onSubmitted: onSubmitted,
      size: size,
      prefix: prepend,
      suffix: append,
    ),
  );
}
