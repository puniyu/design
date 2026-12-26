import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'navigation.dart';

class PCollapseItem<T> extends PNavigationItem<T> {
  const PCollapseItem({
    required super.value,
    required super.label,
    super.disabled,
    required this.content,
  });
  final Widget content;
}

class PCollapse<T> extends StatelessWidget {
  const PCollapse({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.multiple = false,
  });
  final List<PCollapseItem<T>> items;
  final List<T> value;
  final ValueChanged<List<T>> onChanged;
  final bool multiple;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final expanded = multiple ? value.toSet() : null;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: items.map((item) {
        final open =
            expanded?.contains(item.value) ??
            (value.isNotEmpty && value.first == item.value);
        return Container(
          key: ValueKey(item.value),
          decoration: BoxDecoration(
            border: Border(bottom: BorderSide(color: c.border)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: NavigationButton(
                  expanded: open,
                  onPressed: item.disabled
                      ? null
                      : () => onChanged([
                          if (multiple) ...value.where((v) => v != item.value),
                          if (!open) item.value,
                        ]),
                  child: Row(
                    spacing: SakuraSpacing.md,
                    children: [
                      Expanded(child: Text(item.label)),
                      ExcludeSemantics(child: Text(open ? '−' : '+')),
                    ],
                  ),
                ),
              ),
              Visibility(
                visible: open,
                maintainState: true,
                child: Semantics(
                  container: true,
                  label: item.label,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: SakuraSpacing.sm,
                      vertical: SakuraSpacing.md,
                    ),
                    child: item.content,
                  ),
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
