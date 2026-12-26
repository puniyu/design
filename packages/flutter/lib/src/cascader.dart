import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'option.dart';
import 'select/field.dart';

class PCascader<T> extends StatelessWidget {
  const PCascader({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    String? label,
    this.size = PSize.md,
    this.disabled = false,
  }) : _label = label;
  final List<POption<T>> options;
  final List<T> value;
  final ValueChanged<List<T>> onChanged;
  final String? _label;
  String get label =>
      _label ?? PuniyuLocalizations.fallback.t('select.cascader');
  final PSize size;
  final bool disabled;
  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final label = _label ?? t('select.cascader');
    final levels = <Widget>[];
    var choices = options;
    do {
      final level = levels.length;
      final chosen = level < value.length
          ? choices.where((item) => item.value == value[level]).firstOrNull
          : null;
      levels.add(
        SelectField<T?>(
          options: [
            POption<T?>(value: null, label: t('common.select')),
            ...choices,
          ],
          selected: [chosen?.value],
          label: t('select.level', {'label': label, 'level': level + 1}),
          size: size,
          disabled: disabled,
          onPick: (next) =>
              onChanged([...value.take(level), if (next != null) next]),
        ),
      );
      choices = chosen?.children ?? [];
    } while (choices.isNotEmpty);
    return Semantics(
      container: true,
      label: label,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final width = constraints.hasBoundedWidth
              ? constraints.maxWidth
              : 320.0;
          final count = ((width + SakuraSpacing.sm) / (128 + SakuraSpacing.sm))
              .floor()
              .clamp(1, levels.length);
          return Wrap(
            spacing: SakuraSpacing.sm,
            runSpacing: SakuraSpacing.sm,
            children: [
              for (final field in levels)
                SizedBox(
                  width: (width - SakuraSpacing.sm * (count - 1)) / count,
                  child: field,
                ),
            ],
          );
        },
      ),
    );
  }
}
