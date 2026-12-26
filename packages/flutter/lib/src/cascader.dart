import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'option.dart';
import 'select/field.dart';

class PCascader<T> extends StatelessWidget {
  const PCascader({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label = '级联选择',
    this.size = PSize.md,
    this.disabled = false,
  });
  final List<POption<T>> options;
  final List<T> value;
  final ValueChanged<List<T>> onChanged;
  final String label;
  final PSize size;
  final bool disabled;
  @override
  Widget build(BuildContext context) {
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
            POption<T?>(value: null, label: '请选择'),
            ...choices,
          ],
          selected: [chosen?.value],
          label: '$label 第${level + 1}级',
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
          final count = ((width + 8) / 136).floor().clamp(1, levels.length);
          return Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final field in levels)
                SizedBox(
                  width: (width - 8 * (count - 1)) / count,
                  child: field,
                ),
            ],
          );
        },
      ),
    );
  }
}
