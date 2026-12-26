import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'navigation.dart';

class PTabs<T> extends StatefulWidget {
  const PTabs({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    String? label,
    required this.panelBuilder,
  }) : _label = label;
  final List<PNavigationItem<T>> items;
  final T value;
  final ValueChanged<T> onChanged;
  final String? _label;
  String get label =>
      _label ?? PuniyuLocalizations.fallback.t('navigation.tabs');
  final Widget Function(PNavigationItem<T>) panelBuilder;
  @override
  State<PTabs<T>> createState() => _PTabsState<T>();
}

class _PTabsState<T> extends State<PTabs<T>> with NavigationFocus<T, PTabs<T>> {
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
    final active = enabled.contains(widget.value)
        ? widget.value
        : enabled.firstOrNull;
    final c = Sakura.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        keyboard(
          enabled: enabled,
          select: select,
          child: Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.border)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(SakuraSpacing.xs),
              child: Semantics(
                role: SemanticsRole.tabBar,
                explicitChildNodes: true,
                container: true,
                label: widget._label ?? t('navigation.tabs'),
                child: Row(
                  spacing: SakuraSpacing.xs,
                  children: [
                    for (final item in widget.items)
                      NavigationButton(
                        key: ValueKey(item.value),
                        focusNode: item.disabled
                            ? null
                            : (node(item.value)
                                ..skipTraversal = item.value != active),
                        tab: true,
                        selected: !item.disabled && item.value == active,
                        onPressed: item.disabled
                            ? null
                            : () => select(item.value),
                        padding: const EdgeInsets.symmetric(
                          horizontal: SakuraSpacing.lg,
                        ),
                        child: Text(item.label),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        for (final item in widget.items)
          if (!item.disabled && item.value == active)
            Padding(
              key: ValueKey(item.value),
              padding: const EdgeInsets.only(top: SakuraSpacing.md),
              child: Semantics(
                container: true,
                role: SemanticsRole.tabPanel,
                label: item.label,
                child: Focus(child: widget.panelBuilder(item)),
              ),
            ),
      ],
    );
  }
}
