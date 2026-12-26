import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import '../button.dart';
import '../option.dart';

class SelectField<T> extends StatefulWidget {
  const SelectField({
    super.key,
    required this.options,
    required this.selected,
    required this.onPick,
    required this.label,
    required this.size,
    required this.disabled,
    this.placeholder,
    this.searchable = false,
    this.tree = false,
    this.input,
    this.onInput,
    this.onClear,
  });
  final List<POption<T>> options;
  final List<T> selected;
  final ValueChanged<T> onPick;
  final String? label, placeholder, input;
  final ValueChanged<String>? onInput;
  final VoidCallback? onClear;
  final PSize size;
  final bool disabled, searchable, tree;
  @override
  State<SelectField<T>> createState() => _SelectFieldState<T>();
}

typedef _Row<T> = ({POption<T> item, int depth, POption<T>? parent});

class _SelectFieldState<T> extends State<SelectField<T>> {
  final portal = OverlayPortalController();
  final focus = FocusNode();
  final text = TextEditingController();
  final expanded = <T>{};
  final activeKey = GlobalKey();
  int active = -1;
  bool hover = false;
  bool get autocomplete => widget.onInput != null;
  bool get open => portal.isShowing && !widget.disabled;
  String query = '';
  Iterable<_Row<T>> walk(
    List<POption<T>> items, {
    int depth = 0,
    POption<T>? parent,
    bool all = false,
  }) sync* {
    for (final item in items) {
      yield (item: item, depth: depth, parent: parent);
      if (widget.tree && (all || expanded.contains(item.value)))
        yield* walk(item.children, depth: depth + 1, parent: item, all: all);
    }
  }

  late String separator;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    separator = PuniyuLocalizations.of(context).t('select.separator');
    sync();
  }

  Iterable<T> get selection =>
      widget.selected.length > 1 ? widget.selected.toSet() : widget.selected;

  String get display {
    if (widget.input case final input?) return input;
    if (widget.selected.isEmpty) return '';
    final selected = selection;
    return walk(widget.options, all: true)
        .where((row) => selected.contains(row.item.value))
        .map((row) => row.item.label)
        .join(separator);
  }

  List<_Row<T>> get rows => filteredRows(widget).toList();

  Iterable<_Row<T>> filteredRows(SelectField<T> field) {
    final filter = (field.input ?? query.trim()).toLowerCase();
    final options = walk(field.options);
    if (filter.isEmpty) return options;
    return options.where(
      (row) => row.item.label.toLowerCase().contains(filter),
    );
  }

  void sync() {
    final value = open && widget.searchable && !autocomplete ? query : display;
    if (text.text != value)
      text.value = TextEditingValue(
        text: value,
        selection: TextSelection.collapsed(offset: value.length),
      );
  }

  @override
  void initState() {
    super.initState();
    focus.addListener(focusChanged);
  }

  @override
  void didUpdateWidget(SelectField<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (open &&
        (oldWidget.options != widget.options ||
            oldWidget.input != widget.input)) {
      final choices = rows;
      final current = active < 0 ? null : choices.elementAtOrNull(active)?.item;
      if (current == null ||
          current.disabled ||
          current.value !=
              filteredRows(oldWidget).elementAtOrNull(active)?.item.value ||
          autocomplete && oldWidget.input != widget.input) {
        active = initialIndex(choices);
      }
    }
    if (widget.disabled ||
        oldWidget.searchable != widget.searchable ||
        (widget.onClear == null) != (oldWidget.onClear == null)) {
      query = '';
      if (portal.isShowing)
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) close();
        });
    }
    sync();
  }

  @override
  void dispose() {
    focus.dispose();
    text.dispose();
    super.dispose();
  }

  void focusChanged() {
    if (!focus.hasFocus) {
      close();
    } else if (widget.searchable && !autocomplete && !open) {
      text.selection = TextSelection(
        baseOffset: 0,
        extentOffset: text.text.length,
      );
    }
    if (mounted) setState(() {});
  }

  void close() {
    if (!portal.isShowing) return;
    portal.hide();
    setState(() {
      query = '';
      active = -1;
      sync();
    });
  }

  void highlight(int index) {
    setState(() => active = index);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = activeKey.currentContext;
      if (mounted && open && active == index && target != null) {
        Scrollable.ensureVisible(target, alignment: 0.5);
      }
    });
  }

  void show({bool last = false}) {
    if (widget.disabled || open) return;
    focus.requestFocus();
    portal.show();
    sync();
    highlight(initialIndex(rows, last: last));
  }

  int initialIndex(List<_Row<T>> choices, {bool last = false}) {
    if (autocomplete) return -1;
    final values = selection;
    final selected = choices.indexWhere(
      (row) => !row.item.disabled && values.contains(row.item.value),
    );
    if (selected >= 0) return selected;
    return last
        ? choices.lastIndexWhere((row) => !row.item.disabled)
        : choices.indexWhere((row) => !row.item.disabled);
  }

  void edit(String value) {
    if (autocomplete) {
      widget.onInput!(value);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) sync();
      });
    } else {
      query = value;
    }
    if (!open) {
      portal.show();
    }
    highlight(initialIndex(rows));
  }

  void pick(POption<T> item) {
    if (item.disabled || widget.disabled) return;
    widget.onPick(item.value);
    if (widget.onClear == null) {
      close();
    } else {
      query = '';
      sync();
      highlight(rows.indexWhere((row) => row.item.value == item.value));
    }
  }

  void toggle(POption<T> item) {
    if (widget.disabled || item.disabled) return;
    setState(() {
      if (!expanded.remove(item.value)) expanded.add(item.value);
    });
    highlight(rows.indexWhere((row) => row.item.value == item.value));
  }

  KeyEventResult keyPressed(FocusNode node, KeyEvent event) {
    const ignored = KeyEventResult.ignored, handled = KeyEventResult.handled;
    if (event is KeyUpEvent ||
        widget.disabled ||
        !text.value.composing.isCollapsed)
      return ignored;
    final key = event.logicalKey;
    if (open && key == LogicalKeyboardKey.escape) {
      close();
      return handled;
    }
    if (key == LogicalKeyboardKey.tab) {
      close();
      return ignored;
    }
    late final choices = rows;
    late final current = active < 0 ? null : choices.elementAtOrNull(active);
    if (key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.numpadEnter ||
        (!widget.searchable && key == LogicalKeyboardKey.space)) {
      if (autocomplete && (!open || current == null)) return ignored;
      if (!open) {
        show();
      } else if (current != null) {
        pick(current.item);
      }
      return handled;
    }
    final down = key == LogicalKeyboardKey.arrowDown;
    if (down || key == LogicalKeyboardKey.arrowUp) {
      if (!open) {
        show(last: !down);
        if (!autocomplete) return handled;
      }
      final count = choices.length;
      for (var i = 1; i <= count; i++) {
        final index = down ? active + i : (active < 0 ? count : active) - i;
        if (widget.tree && (index < 0 || index >= count)) break;
        if (!choices[index % count].item.disabled) {
          highlight(index % count);
          break;
        }
      }
      return handled;
    }
    if (!open || widget.searchable) return ignored;
    if (key == LogicalKeyboardKey.home || key == LogicalKeyboardKey.end) {
      highlight(
        key == LogicalKeyboardKey.home
            ? choices.indexWhere((row) => !row.item.disabled)
            : choices.lastIndexWhere((row) => !row.item.disabled),
      );
      return handled;
    }
    final right = key == LogicalKeyboardKey.arrowRight;
    if (widget.tree &&
        current != null &&
        (right || key == LogicalKeyboardKey.arrowLeft)) {
      if (current.item.children.isNotEmpty &&
          expanded.contains(current.item.value) != right) {
        toggle(current.item);
      } else {
        final next = choices.indexWhere(
          (row) =>
              !row.item.disabled &&
              (right ? row.parent == current.item : row.item == current.parent),
        );
        if (next >= 0) highlight(next);
      }
      return handled;
    }
    return ignored;
  }

  Widget option(_Row<T> row, int index, bool selected) {
    final c = Sakura.of(context);
    final item = row.item;
    final branch = widget.tree && item.children.isNotEmpty;
    final opened = expanded.contains(item.value);
    final height = widget.size.heightOf(context);
    final color = item.disabled ? c.disabledForeground : c.foreground;
    return Semantics(
      key: index == active ? activeKey : null,
      selected: selected,
      enabled: !item.disabled,
      expanded: branch ? opened : null,
      liveRegion: index == active,
      child: focusFrame(
        color: c.focus,
        focused: index == active && !item.disabled,
        child: Ink(
          color: item.disabled ? c.disabledBackground : null,
          child: InkWell(
            canRequestFocus: false,
            hoverColor: c.surfaceHover,
            highlightColor: c.surfaceActive,
            onTap: item.disabled ? null : () => pick(item),
            child: Container(
              constraints: BoxConstraints(minHeight: height),
              padding: EdgeInsetsDirectional.only(
                start: SakuraSpacing.sm + row.depth * SakuraSpacing.lg,
                end: SakuraSpacing.sm,
              ),
              child: Row(
                children: [
                  if (branch)
                    SizedBox.square(
                      dimension: height,
                      child: Focus(
                        descendantsAreFocusable: false,
                        canRequestFocus: false,
                        child: PButton.icon(
                          size: widget.size,
                          variant: PButtonVariant.ghost,
                          label: PuniyuLocalizations.of(context)
                              .t(opened ? 'common.collapse' : 'common.expand'),
                          onPressed: item.disabled ? null : () => toggle(item),
                          icon: Icon(
                            opened ? Icons.expand_more : Icons.chevron_right,
                            color: color,
                          ),
                        ),
                      ),
                    ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        vertical: SakuraSpacing.xs,
                      ),
                      child: Text(
                        item.label,
                        style: Sakura.textStyle(
                          context,
                          size: SakuraTypography.body.size,
                          height: SakuraTypography.body.height,
                        ).copyWith(color: color),
                      ),
                    ),
                  ),
                  if (selected)
                    Icon(Icons.check, size: widget.size.iconSize, color: color),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget panel(BuildContext context, OverlayChildLayoutInfo info) {
    final choices = rows;
    if (!open || autocomplete && choices.isEmpty)
      return const SizedBox.shrink();
    final c = Sakura.of(context);
    final selected = selection;
    final origin = MatrixUtils.transformPoint(
      info.childPaintTransform,
      Offset.zero,
    );
    final viewport =
        info.overlaySize.height - MediaQuery.viewInsetsOf(context).bottom;
    final below =
        viewport - origin.dy - info.childSize.height - SakuraSpacing.xs;
    final above = origin.dy - SakuraSpacing.xs;
    final limit = math.min(280.0, viewport / 2);
    final up = below < limit && above > below;
    return Positioned(
      left: origin.dx,
      width: info.childSize.width,
      top: up ? null : origin.dy + info.childSize.height + SakuraSpacing.xs,
      bottom: up ? info.overlaySize.height - above : null,
      child: TextFieldTapRegion(
        groupId: this,
        child: Material(
          elevation: 4,
          color: c.surfaceRaised,
          shape: RoundedRectangleBorder(
            borderRadius: Sakura.radius,
            side: BorderSide(color: c.borderControl),
          ),
          clipBehavior: Clip.antiAlias,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: math.max(0, math.min(limit, up ? above : below)),
            ),
            child: SingleChildScrollView(
              primary: false,
              padding: const EdgeInsets.all(SakuraSpacing.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                spacing: SakuraSpacing.xs,
                children: [
                  if (choices.isEmpty)
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        PuniyuLocalizations.of(context).t(
                          widget.options.isEmpty
                              ? 'select.noOptions'
                              : 'select.noMatch',
                        ),
                        style: TextStyle(color: c.foreground),
                      ),
                    ),
                  for (final (index, row) in choices.indexed)
                    option(row, index, selected.contains(row.item.value)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final c = Sakura.of(context);
    final enabled = !widget.disabled;
    final height = widget.size.heightOf(context);
    final color = enabled ? c.foreground : c.disabledForeground;
    late final shown = open && widget.searchable ? display : text.text;
    final clear = widget.onClear != null && shown.isNotEmpty;
    final visible = open && (!autocomplete || filteredRows(widget).isNotEmpty);
    final radius = Sakura.radius;
    return OverlayPortal.overlayChildLayoutBuilder(
      controller: portal,
      overlayChildBuilder: panel,
      child: Semantics(
        label: widget.label,
        expanded: visible,
        enabled: enabled,
        child: Focus(
          canRequestFocus: false,
          onKeyEvent: keyPressed,
          child: MouseRegion(
            onEnter: (_) => setState(() => hover = true),
            onExit: (_) => setState(() => hover = false),
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: enabled ? c.surface : c.disabledBackground,
                borderRadius: radius,
                border: Border.all(
                  color: enabled && hover
                      ? c.foregroundSecondary
                      : c.borderControl,
                ),
                boxShadow: focus.hasFocus && enabled
                    ? [
                        BoxShadow(color: c.focus, spreadRadius: 4),
                        BoxShadow(color: c.surface, spreadRadius: 2),
                      ]
                    : null,
              ),
              child: TextField(
                groupId: this,
                controller: text,
                focusNode: focus,
                enabled: enabled,
                readOnly: !widget.searchable,
                showCursor: widget.searchable,
                enableInteractiveSelection: widget.searchable,
                onChanged: edit,
                onTapAlwaysCalled: true,
                onTap: () {
                  if (open && !widget.searchable) {
                    close();
                  } else {
                    show();
                  }
                },
                onTapOutside: (_) => focus.unfocus(),
                style: Sakura.textStyle(
                  context,
                  size: SakuraTypography.body.size,
                  height: SakuraTypography.body.height,
                ).copyWith(color: color),
                textAlignVertical: TextAlignVertical.center,
                decoration: InputDecoration(
                  isDense: true,
                  border: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: SakuraSpacing.md,
                  ),
                  constraints: BoxConstraints(minHeight: height),
                  hintText:
                      open &&
                          widget.searchable &&
                          !autocomplete &&
                          shown.isNotEmpty
                      ? shown
                      : widget.placeholder ??
                            t(
                              widget.searchable
                                  ? 'common.search'
                                  : 'common.select',
                            ),
                  hintStyle: TextStyle(
                    color: enabled ? c.foregroundSecondary : color,
                  ),
                  suffixIconConstraints: BoxConstraints.tightFor(
                    width: height,
                    height: height,
                  ),
                  suffixIcon: autocomplete
                      ? null
                      : clear
                      ? Tooltip(
                          message: t('common.clear'),
                          excludeFromSemantics: true,
                          child: PButton.icon(
                            label: t('common.clear'),
                            variant: PButtonVariant.ghost,
                            size: widget.size,
                            icon: const Icon(Icons.close),
                            onPressed: enabled
                                ? () {
                                    widget.onClear!();
                                    close();
                                  }
                                : null,
                          ),
                        )
                      : IgnorePointer(
                          child: Icon(
                            Icons.arrow_drop_down,
                            size: widget.size.iconSize,
                            color: color,
                          ),
                        ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
