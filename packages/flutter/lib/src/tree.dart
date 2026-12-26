import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';

class PTreeItem<T extends Object> {
  const PTreeItem({
    required this.value,
    required this.label,
    this.disabled = false,
    this.children = const [],
  });
  final T value;
  final String label;
  final bool disabled;
  final List<PTreeItem<T>> children;
}

class PTree<T extends Object> extends StatefulWidget {
  const PTree({
    super.key,
    required this.items,
    String? label,
    this.value,
    this.expanded,
    this.onValueChange,
    this.onExpandedChange,
  }) : _label = label;
  final List<PTreeItem<T>> items;
  final String? _label;
  String get label => _label ?? PuniyuLocalizations.fallback.t('tree.label');
  final T? value;
  final List<T>? expanded;
  final ValueChanged<T>? onValueChange;
  final ValueChanged<List<T>>? onExpandedChange;
  @override
  State<PTree<T>> createState() => _TreeState<T>();
}

typedef _Row<T extends Object> = ({
  PTreeItem<T> item,
  int depth,
  int position,
  int size,
  T? parent,
  bool? open,
});

class _TreeState<T extends Object> extends State<PTree<T>> {
  T? selection, current;
  List<T> branches = [];
  final focus = FocusNode();
  final activeKey = GlobalKey();
  bool focused = false;
  @override
  void dispose() {
    focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final c = Sakura.of(context);
    final height = PSize.md.heightOf(context);
    final selected = widget.value ?? selection;
    final opened = widget.expanded ?? branches;
    final expanded = opened.toSet();
    final rows = <_Row<T>>[];
    final enabled = <_Row<T>>[];
    void visit(List<PTreeItem<T>> items, int depth, T? parent) {
      for (final (i, item) in items.indexed) {
        final open = item.children.isEmpty
            ? null
            : expanded.contains(item.value);
        final row = (
          item: item,
          depth: depth,
          position: i + 1,
          size: items.length,
          parent: parent,
          open: open,
        );
        rows.add(row);
        if (!item.disabled) enabled.add(row);
        if (open == true) visit(item.children, depth + 1, item.value);
      }
    }

    visit(widget.items, 0, null);
    _Row<T>? find(T? key) => key == null
        ? null
        : enabled.where((r) => r.item.value == key).firstOrNull;
    final active = find(current) ?? find(selected) ?? enabled.firstOrNull;
    void activate(T key) {
      focus.requestFocus();
      setState(() => current = key);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final target = activeKey.currentContext;
        if (target != null) Scrollable.ensureVisible(target, alignment: .5);
      });
    }

    void select(T key) {
      activate(key);
      if (selected == key) return;
      if (widget.value == null) selection = key;
      widget.onValueChange?.call(key);
    }

    void toggle(_Row<T> row) {
      final key = row.item.value;
      activate(key);
      final next = row.open == true
          ? opened.where((v) => v != key).toList()
          : [...opened, key];
      if (widget.expanded == null) branches = next;
      widget.onExpandedChange?.call(next);
    }

    KeyEventResult navigate(FocusNode node, KeyEvent event) {
      final keyboard = HardwareKeyboard.instance;
      if (active == null ||
          event is KeyUpEvent ||
          keyboard.isAltPressed ||
          keyboard.isControlPressed ||
          keyboard.isMetaPressed)
        return KeyEventResult.ignored;
      final index = enabled.indexOf(active);
      _Row<T>? next;
      switch (event.logicalKey) {
        case LogicalKeyboardKey.home:
          next = enabled.first;
        case LogicalKeyboardKey.end:
          next = enabled.last;
        case LogicalKeyboardKey.arrowDown:
          if (index + 1 < enabled.length) next = enabled[index + 1];
        case LogicalKeyboardKey.arrowUp:
          if (index > 0) next = enabled[index - 1];
        case LogicalKeyboardKey.arrowRight:
          if (active.open == false) {
            toggle(active);
          } else if (active.open == true) {
            next = enabled
                .where((r) => r.parent == active.item.value)
                .firstOrNull;
          }
        case LogicalKeyboardKey.arrowLeft:
          if (active.open == true) {
            toggle(active);
          } else {
            next = find(active.parent);
          }
        case LogicalKeyboardKey.enter:
        case LogicalKeyboardKey.space:
          select(active.item.value);
        default:
          return KeyEventResult.ignored;
      }
      if (next != null) activate(next.item.value);
      return KeyEventResult.handled;
    }

    Widget buildRow(_Row<T> row) {
      final item = row.item;
      final chosen = selected == item.value;
      final disabled = item.disabled;
      final fg = disabled
          ? c.disabledForeground
          : chosen
          ? c.accentForeground
          : c.foreground;
      final highlight = focused && row == active;
      final branch = row.open != null;
      return Semantics(
        key: row == active ? activeKey : ValueKey(item.value),
        container: true,
        enabled: !disabled,
        selected: chosen,
        focused: highlight,
        expanded: row.open,
        label: item.label,
        value: t('tree.position', {
          'level': row.depth + 1,
          'position': row.position,
          'total': row.size,
        }),
        onTap: disabled ? null : () => select(item.value),
        onExpand: !disabled && row.open == false ? () => toggle(row) : null,
        onCollapse: !disabled && row.open == true ? () => toggle(row) : null,
        excludeSemantics: true,
        child: focusFrame(
          color: c.focus,
          focused: highlight && !disabled,
          radius: SakuraRadius.md,
          child: Material(
            color: disabled
                ? c.disabledBackground
                : chosen
                ? c.accentBackground
                : Colors.transparent,
            borderRadius: Sakura.radius,
            child: InkWell(
              canRequestFocus: false,
              borderRadius: Sakura.radius,
              hoverColor: c.surfaceHover,
              highlightColor: c.surfaceActive,
              onTap: disabled ? null : () => select(item.value),
              child: Container(
                foregroundDecoration: BoxDecoration(
                  border: chosen
                      ? BorderDirectional(
                          start: BorderSide(color: fg, width: 2),
                        )
                      : null,
                ),
                padding: EdgeInsetsDirectional.only(
                  start: row.depth * SakuraSpacing.lg,
                ),
                child: Row(
                  children: [
                    SizedBox.square(
                      dimension: height,
                      child: branch
                          ? Focus(
                              canRequestFocus: false,
                              descendantsAreFocusable: false,
                              child: PButton.icon(
                                variant: PButtonVariant.ghost,
                                label: row.open!
                                    ? t('common.collapse')
                                    : t('common.expand'),
                                onPressed: disabled ? null : () => toggle(row),
                                icon: Icon(
                                  row.open!
                                      ? Icons.expand_more
                                      : Icons.chevron_right,
                                  color: fg,
                                ),
                              ),
                            )
                          : null,
                    ),
                    Expanded(
                      child: Text(
                        item.label,
                        style: TextStyle(
                          fontSize: SakuraTypography.body.size,
                          height: SakuraTypography.body.height,
                          color: fg,
                          fontWeight: chosen
                              ? FontWeight.w600
                              : FontWeight.w400,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    return Semantics(
      container: true,
      label: widget._label ?? t('tree.label'),
      child: Focus(
        focusNode: focus,
        canRequestFocus: enabled.isNotEmpty,
        onFocusChange: (v) => setState(() => focused = v),
        onKeyEvent: navigate,
        child: SingleChildScrollView(
          primary: false,
          padding: const EdgeInsets.all(SakuraSpacing.xs),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            spacing: SakuraSpacing.xs,
            children: rows.map(buildRow).toList(),
          ),
        ),
      ),
    );
  }
}
