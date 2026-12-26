import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'date_picker.dart';

class PDateRangePicker extends StatelessWidget {
  const PDateRangePicker({
    super.key,
    required this.onChanged,
    this.value = ('', ''),
    this.startLabel = '开始日期',
    this.endLabel = '结束日期',
    this.clearLabel = '清空',
    this.min = '0001-01-01',
    this.max = '9999-12-31',
    this.size = PSize.md,
    this.disabled = false,
    this.readOnly = false,
  });
  final (String, String) value;
  final ValueChanged<(String, String)>? onChanged;
  final String startLabel, endLabel, clearLabel, min, max;
  final PSize size;
  final bool disabled, readOnly;

  bool _valid(String text) {
    if (text.isEmpty) return true;
    final date = DateTime.tryParse(text);
    return date != null &&
        date.toIso8601String().substring(0, 10) == text &&
        text.compareTo(min) >= 0 &&
        text.compareTo(max) <= 0;
  }

  @override
  Widget build(BuildContext context) {
    final (start, end) = value;
    final blocked = disabled || readOnly || onChanged == null;
    final error = min.compareTo(max) > 0 || !_valid(start) || !_valid(end)
        ? '请选择 $min 至 $max 之间的日期'
        : end.isNotEmpty && start.compareTo(end) > 0
        ? '结束日期不能早于开始日期'
        : '';
    Widget field(String label, String text, bool first) {
      if (readOnly && !disabled)
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            SelectableText(text.isEmpty ? 'YYYY-MM-DD' : text),
          ],
        );
      return PDatePicker(
        label: label,
        value: text,
        size: size,
        min: min,
        max: max,
        disabled: disabled,
        onChanged: blocked
            ? null
            : (next) => onChanged?.call(first ? (next, end) : (start, next)),
      );
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            field(startLabel, start, true),
            field(endLabel, end, false),
            PButton(
              size: size,
              variant: PButtonVariant.secondary,
              disabled: blocked || (start.isEmpty && end.isEmpty),
              onPressed: blocked ? null : () => onChanged?.call(('', '')),
              child: Text(clearLabel),
            ),
          ],
        ),
        if (error.isNotEmpty)
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: TextStyle(color: Sakura.of(context).dangerForeground),
            ),
          ),
      ],
    );
  }
}
