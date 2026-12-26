import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'date_picker.dart';

class PDateRangePicker extends StatelessWidget {
  const PDateRangePicker({
    super.key,
    required this.onChanged,
    this.value = ('', ''),
    String? startLabel,
    String? endLabel,
    this.min = '0001-01-01',
    this.max = '9999-12-31',
    this.size = PSize.md,
    this.disabled = false,
    this.readOnly = false,
  }) : _startLabel = startLabel,
       _endLabel = endLabel;
  final (String, String) value;
  final ValueChanged<(String, String)>? onChanged;
  final String? _startLabel;
  String get startLabel =>
      _startLabel ?? PuniyuLocalizations.fallback.t('date.start');
  final String? _endLabel;
  String get endLabel =>
      _endLabel ?? PuniyuLocalizations.fallback.t('date.end');
  final String min, max;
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
    final strings = PuniyuLocalizations.of(context);
    final material = MaterialLocalizations.of(context);
    String display(String text) {
      final date = DateTime.tryParse(text);
      return date != null &&
              date.toIso8601String().startsWith(text) &&
              text.length == 10
          ? material.formatCompactDate(date)
          : text;
    }

    final (start, end) = value;
    final blocked = disabled || readOnly || onChanged == null;
    final error = min.compareTo(max) > 0 || !_valid(start) || !_valid(end)
        ? strings.t('date.range', {'min': display(min), 'max': display(max)})
        : end.isNotEmpty && start.compareTo(end) > 0
        ? strings.t('date.order')
        : '';
    Widget field(String label, String text, bool first) {
      if (readOnly && !disabled)
        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label),
            SelectableText(
              text.isEmpty ? strings.t('date.label') : display(text),
            ),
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
          spacing: SakuraSpacing.sm,
          runSpacing: SakuraSpacing.sm,
          crossAxisAlignment: WrapCrossAlignment.end,
          children: [
            field(_startLabel ?? strings.t('date.start'), start, true),
            field(_endLabel ?? strings.t('date.end'), end, false),
            PButton(
              size: size,
              variant: PButtonVariant.secondary,
              disabled: blocked || (start.isEmpty && end.isEmpty),
              onPressed: blocked ? null : () => onChanged?.call(('', '')),
              child: Text(strings.t('common.clear')),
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
