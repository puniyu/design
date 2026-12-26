import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'picker_button.dart';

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
    final strings = PuniyuLocalizations.of(context);
    final display = selected == null
        ? strings.t('date.label')
        : MaterialLocalizations.of(context).formatCompactDate(selected);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: Sakura.textStyle(
              context,
              size: SakuraTypography.body.size,
              height: SakuraTypography.body.height,
            ).copyWith(color: Sakura.of(context).foreground),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: PickerButton(
            size: size,
            focusNode: focusNode,
            icon: Icons.calendar_today,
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
            child: Text(display),
          ),
        ),
      ],
    );
  }
}
