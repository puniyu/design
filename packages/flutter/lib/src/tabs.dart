import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'navigation.dart';

class PTabs<T> extends StatefulWidget {
  const PTabs({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    this.label = '选项卡',
    required this.panelBuilder,
  });
  final List<PNavigationItem<T>> items;
  final T value;
  final ValueChanged<T> onChanged;
  final String label;
  final Widget Function(PNavigationItem<T>) panelBuilder;
  @override
  State<PTabs<T>> createState() => _PTabsState<T>();
}

class _PTabsState<T> extends State<PTabs<T>> with NavigationFocus<T, PTabs<T>> {
  @override
  Widget build(BuildContext context) {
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
          select: widget.onChanged,
          child: Container(
            decoration: BoxDecoration(
              border: Border(bottom: BorderSide(color: c.border)),
            ),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.all(4),
              child: Semantics(
                role: SemanticsRole.tabBar,
                explicitChildNodes: true,
                container: true,
                label: widget.label,
                child: Row(
                  spacing: 4,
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
                            : () => widget.onChanged(item.value),
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Text(item.label),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        for (final item in widget.items)
          Visibility(
            key: ValueKey(item.value),
            maintainState: true,
            visible: !item.disabled && item.value == active,
            child: Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Semantics(
                container: true,
                role: SemanticsRole.tabPanel,
                label: item.label,
                child: Focus(child: widget.panelBuilder(item)),
              ),
            ),
          ),
      ],
    );
  }
}
