import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'toggle.dart';

class PSwitch extends StatelessWidget {
  const PSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    required this.label,
    this.size = PSize.md,
    this.disabled = false,
    this.focusNode,
  });
  final bool value;
  final ValueChanged<bool>? onChanged;
  final String label;
  final PSize size;
  final bool disabled;

  final FocusNode? focusNode;
  @override
  Widget build(BuildContext context) => Toggle(
    value: value,
    onChanged: disabled ? null : onChanged,
    label: label,
    size: size,
    isSwitch: true,
    focusNode: focusNode,
  );
}
