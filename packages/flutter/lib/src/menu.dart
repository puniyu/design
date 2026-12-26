import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';

import 'navigation.dart';

class PMenuItem<T> extends PNavigationItem<T> {
  const PMenuItem({
    required super.value,
    required super.label,
    super.disabled,
    this.children = const [],
    this.href,
  });
  final List<PMenuItem<T>> children;
  final String? href;
}

class PMenu<T> extends StatefulWidget {
  const PMenu({
    super.key,
    required this.items,
    required this.value,
    required this.onChanged,
    String? label,
    this.onNavigate,
  }) : _label = label;
  final List<PMenuItem<T>> items;
  final T value;
  final String? _label;
  String get label =>
      _label ?? PuniyuLocalizations.fallback.t('navigation.menu');
  final ValueChanged<T> onChanged;
  final ValueChanged<String>? onNavigate;
  @override
  State<PMenu<T>> createState() => _PMenuState<T>();
}

class _PMenuState<T> extends State<PMenu<T>> with NavigationFocus<T, PMenu<T>> {
  final expanded = <T>{};
  bool reveal(PMenuItem<T> item) {
    if (item.children.isEmpty) return item.value == widget.value;
    if (!item.children.any(reveal)) return false;
    expanded.add(item.value);
    return true;
  }

  @override
  void initState() {
    super.initState();
    widget.items.any(reveal);
  }

  @override
  void didUpdateWidget(PMenu<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.value != widget.value || oldWidget.items != widget.items)
      widget.items.any(reveal);
  }

  void toggle(T value) => setState(() {
    if (!expanded.remove(value)) expanded.add(value);
  });
  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final visible = <T, PMenuItem<T>>{};
    final parents = <T, T>{};
    final rows = <Widget>[];
    void append(PMenuItem<T> item, int depth) {
      final value = item.value;
      final group = item.children.isNotEmpty;
      final open = group && !item.disabled && expanded.contains(value);
      if (!item.disabled) visible[value] = item;
      rows.add(
        Padding(
          key: ValueKey(value),
          padding: EdgeInsetsDirectional.only(start: depth * SakuraSpacing.lg),
          child: NavigationButton(
            focusNode: item.disabled ? null : node(value),
            selected: group ? null : value == widget.value,
            expanded: group ? open : null,
            link: !group && item.href != null,
            padding: const EdgeInsets.symmetric(
              horizontal: SakuraSpacing.md,
              vertical: 6,
            ),
            onPressed: item.disabled
                ? null
                : () {
                    if (group) {
                      toggle(value);
                      return;
                    }
                    if (value != widget.value) widget.onChanged(value);
                    if (item.href case final href?) {
                      if (widget.onNavigate != null) {
                        widget.onNavigate!(href);
                      } else {
                        Navigator.of(context).pushNamed(href);
                      }
                    }
                  },
            child: Row(
              children: [
                Expanded(child: Text(item.label)),
                if (group)
                  Icon(
                    open ? Icons.expand_more : Icons.chevron_right,
                    size: PSize.sm.iconSize,
                  ),
              ],
            ),
          ),
        ),
      );
      if (open) {
        for (final child in item.children) {
          parents[child.value] = value;
          append(child, depth + 1);
        }
      }
    }

    for (final item in widget.items) {
      append(item, 0);
    }
    return keyboard(
      enabled: visible.keys.toList(),
      vertical: true,
      branch: (value, right) {
        final item = visible[value]!;
        if (item.children.isNotEmpty) {
          if (expanded.contains(value) != right) {
            toggle(value);
            return;
          }
          if (right) {
            for (final child in item.children) {
              if (!child.disabled) {
                node(child.value).requestFocus();
                break;
              }
            }
            return;
          }
        }
        if (!right && parents.containsKey(value))
          node(parents[value] as T).requestFocus();
      },
      child: Semantics(
        role: SemanticsRole.navigation,
        explicitChildNodes: true,
        container: true,
        label: widget._label ?? t('navigation.menu'),
        child: SizedBox(
          width: 224,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: rows,
          ),
        ),
      ),
    );
  }
}
