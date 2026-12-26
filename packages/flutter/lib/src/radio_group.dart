import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'option.dart';
import 'radio.dart';

class PRadioGroup<T> extends StatelessWidget {
  const PRadioGroup({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label,
    this.size = PSize.md,
    this.disabled = false,
    this.segmented = false,
  });
  final List<POption<T>> items;
  final T? value;
  final ValueChanged<T>? onChanged;
  final String? label;
  final PSize size;
  final bool disabled;
  final bool segmented;
  @override
  Widget build(BuildContext context) {
    final choices = Wrap(
      spacing: segmented ? SakuraSpacing.xs : SakuraSpacing.lg,
      runSpacing: SakuraSpacing.xs,
      children: [
        for (final item in items)
          PRadio<T>(
            key: ValueKey(item.value),
            value: item.value,
            label: item.label,
            size: size,
            disabled: disabled || item.disabled || onChanged == null,
            segmented: segmented,
          ),
      ],
    );
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: label,
      child: RadioGroup<T>(
        groupValue: value,
        onChanged: (next) {
          if (next != null) onChanged?.call(next);
        },
        child: segmented
            ? Container(
                padding: const EdgeInsets.all(SakuraSpacing.xs),
                decoration: BoxDecoration(
                  color: Sakura.of(context).surfaceMuted,
                  borderRadius: BorderRadius.circular(SakuraRadius.md),
                ),
                child: choices,
              )
            : choices,
      ),
    );
  }
}
