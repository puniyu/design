import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';

import 'navigation.dart';

class PSteps<T> extends StatefulWidget {
  const PSteps({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    String? label,
    this.itemBuilder,
  }) : _label = label;
  final List<PNavigationItem<T>> items;
  final T value;
  final ValueChanged<T> onChanged;
  final String? _label;
  String get label =>
      _label ?? PuniyuLocalizations.fallback.t('navigation.steps');
  final Widget Function(PNavigationItem<T>)? itemBuilder;
  @override
  State<PSteps<T>> createState() => _PStepsState<T>();
}

class _PStepsState<T> extends State<PSteps<T>>
    with NavigationFocus<T, PSteps<T>> {
  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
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
        label: widget._label ?? t('navigation.steps'),
        child: Padding(
          padding: const EdgeInsets.all(SakuraSpacing.xs),
          child: Wrap(
            spacing: SakuraSpacing.sm,
            runSpacing: SakuraSpacing.sm,
            children: [
              for (final (index, item) in widget.items.indexed)
                NavigationButton(
                  key: ValueKey(item.value),
                  focusNode: item.disabled ? null : node(item.value),
                  onPressed: item.disabled ? null : () => select(item.value),
                  selected: index == current,
                  finished: index < current,
                  secondary: true,
                  height: SakuraSize.touch,
                  padding: const EdgeInsets.symmetric(
                    horizontal: SakuraSpacing.md,
                    vertical: SakuraSpacing.sm,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: SakuraSpacing.sm,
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
                            semanticsLabel: index < current
                                ? t('navigation.completed')
                                : null,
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
