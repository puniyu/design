import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'option.dart';
import 'select/field.dart';

class PTreeSelect<T> extends StatelessWidget {
  const PTreeSelect({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    String? label,
    this.placeholder,
    this.size = PSize.md,
    this.disabled = false,
  }) : _label = label;
  final List<POption<T>> items;
  final T? value;
  final ValueChanged<T> onChanged;
  final String? _label;
  String get label => _label ?? PuniyuLocalizations.fallback.t('select.tree');
  final String? placeholder;
  final PSize size;
  final bool disabled;
  @override
  Widget build(BuildContext context) => SelectField<T>(
    options: items,
    selected: [if (value != null) value as T],
    label: _label ?? PuniyuLocalizations.of(context).t('select.tree'),
    placeholder: placeholder,
    size: size,
    disabled: disabled,
    tree: true,
    onPick: onChanged,
  );
}
