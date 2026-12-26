import 'package:material_ui/material_ui.dart';

import 'navigation.dart';

class PSteps<T> extends StatefulWidget {
  const PSteps({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label = '步骤',
    this.itemBuilder,
  });
  final List<PNavigationItem<T>> items;
  final T value;
  final ValueChanged<T> onChanged;
  final String label;
  final Widget Function(PNavigationItem<T>)? itemBuilder;
  @override
  State<PSteps<T>> createState() => _PStepsState<T>();
}

class _PStepsState<T> extends State<PSteps<T>>
    with NavigationFocus<T, PSteps<T>> {
  @override
  Widget build(BuildContext context) {
    void select(T value) {
      if (value != widget.value) widget.onChanged(value);
    }

    final enabled = [
      for (final item in widget.items)
        if (!item.disabled) item.value,
    ];
    final current = widget.items.indexWhere(
      (item) => item.value == widget.value,
    );
    return keyboard(
      enabled: enabled,
      vertical: true,
      select: select,
      child: Semantics(
        container: true,
        label: widget.label,
        child: Padding(
          padding: const EdgeInsets.all(4),
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final (index, item) in widget.items.indexed)
                NavigationButton(
                  key: ValueKey(item.value),
                  focusNode: item.disabled ? null : node(item.value),
                  onPressed: item.disabled ? null : () => select(item.value),
                  selected: index == current,
                  finished: index < current,
                  secondary: true,
                  height: 44,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 8,
                    children: [
                      Builder(
                        builder: (context) => Container(
                          alignment: Alignment.center,
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: DefaultTextStyle.of(context).style.color!,
                            ),
                          ),
                          child: Text(
                            index < current ? '✓' : '${index + 1}',
                            semanticsLabel: index < current ? '已完成' : null,
                          ),
                        ),
                      ),
                      Flexible(
                        child:
                            widget.itemBuilder?.call(item) ?? Text(item.label),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
