import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';

DateTime? _parse(String? text) {
  final date = DateTime.tryParse(text ?? '');
  return date != null && date.year > 0 && _format(date) == text ? date : null;
}

String _format(DateTime date) => date.toIso8601String().substring(0, 10);

class PDatePicker extends StatelessWidget {
  const PDatePicker({
    super.key,
    required this.label,
    required this.onChanged,
    this.value = '',
    this.size = PSize.md,
    this.disabled = false,
    this.focusNode,
    this.min,
    this.max,
  });
  final String label, value;
  final ValueChanged<String>? onChanged;
  final PSize size;
  final bool disabled;
  final FocusNode? focusNode;
  final String? min, max;
  @override
  Widget build(BuildContext context) {
    final first = _parse(min) ?? DateTime(1);
    final last = _parse(max) ?? DateTime(9999, 12, 31);
    final selected = _parse(value);
    final today = selected ?? DateTime.now();
    final initial = today.isBefore(first)
        ? first
        : today.isAfter(last)
        ? last
        : today;
    final display = selected == null ? 'YYYY-MM-DD' : value;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: Sakura.textStyle(
              context,
              size: 14,
              height: 1.5,
            ).copyWith(color: Sakura.of(context).foreground),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: PButton(
            size: size,
            focusNode: focusNode,
            variant: PButtonVariant.secondary,
            disabled: disabled || last.isBefore(first),
            onPressed: onChanged == null
                ? null
                : () async {
                    final result = await showDatePicker(
                      context: context,
                      firstDate: first,
                      lastDate: last,
                      initialDate: initial,
                      helpText: label,
                    );
                    if (result == null || !context.mounted) return;
                    final current = context.widget as PDatePicker;
                    if (current.disabled ||
                        current.value != value ||
                        current.min != min ||
                        current.max != max)
                      return;
                    if (_format(result) != value)
                      current.onChanged?.call(_format(result));
                  },
            child: Wrap(
              spacing: 12,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [Text(display), const Icon(Icons.calendar_today)],
            ),
          ),
        ),
      ],
    );
  }
}
