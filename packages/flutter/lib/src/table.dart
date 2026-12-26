import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';

import 'scroll_area.dart';

class PTableColumn<T> {
  const PTableColumn({
    required this.key,
    required this.label,
    required this.value,
    this.sortable = false,
    this.numeric = false,
    this.compare,
  });
  final String key, label;
  final Object? Function(T row) value;
  final bool sortable, numeric;
  final Comparator<T>? compare;
}

class PTable<T> extends StatefulWidget {
  const PTable({
    super.key,
    required this.rows,
    required this.columns,
    required this.rowKey,
    String? label,
    this.empty = const _EmptyLabel(),
    this.renderCell,
  }) : _label = label;
  final List<T> rows;
  final List<PTableColumn<T>> columns;
  final Object Function(T row) rowKey;
  final String? _label;
  String get label => _label ?? PuniyuLocalizations.fallback.t('table.label');
  final Widget empty;
  final Widget Function(T row, PTableColumn<T> column, Object? value)?
  renderCell;
  @override
  State<PTable<T>> createState() => _TableState<T>();
}

class _TableState<T> extends State<PTable<T>> {
  String? sort;
  bool ascending = true;
  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final c = Sakura.of(context);
    final column = widget.columns
        .where((col) => col.sortable && col.key == sort)
        .firstOrNull;
    final rows = widget.rows.indexed.toList();
    if (column != null) {
      final values = column.compare == null
          ? widget.rows.map(column.value).toList()
          : null;
      rows.sort((a, b) {
        final x = values?[a.$1], y = values?[b.$1];
        final result =
            column.compare?.call(a.$2, b.$2) ??
            (x is num && y is num
                ? x.compareTo(y)
                : x.toString().compareTo(y.toString()));
        return result == 0
            ? a.$1.compareTo(b.$1)
            : ascending
            ? result
            : -result;
      });
    }
    Widget cell(PTableColumn<T> col, Widget child) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: Align(
        alignment: col.numeric
            ? AlignmentDirectional.centerEnd
            : AlignmentDirectional.centerStart,
        child: child,
      ),
    );
    Widget header(PTableColumn<T> col) {
      final active = col == column;
      final arrow = !active
          ? '↕'
          : ascending
          ? '↑'
          : '↓';
      return cell(
        col,
        Semantics(
          header: true,
          value: !col.sortable
              ? null
              : !active
              ? t('table.unsorted')
              : ascending
              ? t('table.ascending')
              : t('table.descending'),
          child: !col.sortable
              ? Text(
                  col.label,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                )
              : TextButton(
                  clipBehavior: Clip.none,
                  style: ButtonStyle(
                    foregroundColor: WidgetStatePropertyAll(c.foreground),
                    minimumSize: WidgetStatePropertyAll(
                      Size(44, PSize.md.heightOf(context)),
                    ),
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    padding: const WidgetStatePropertyAll(
                      EdgeInsets.symmetric(horizontal: 8),
                    ),
                    overlayColor: WidgetStateProperty.resolveWith(
                      (s) => s.contains(WidgetState.pressed)
                          ? c.surfaceActive
                          : s.contains(WidgetState.hovered)
                          ? c.surfaceHover
                          : null,
                    ),
                    shape: const WidgetStatePropertyAll(
                      RoundedRectangleBorder(borderRadius: Sakura.radius),
                    ),
                    backgroundBuilder: buttonFocusBuilder(c.focus),
                  ),
                  onPressed: () => setState(() {
                    ascending = !active || !ascending;
                    sort = col.key;
                  }),
                  child: Text(
                    '${col.label} $arrow',
                    semanticsLabel: col.label,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                ),
        ),
      );
    }

    Widget data(T row, PTableColumn<T> col) {
      final value = col.value(row);
      return cell(
        col,
        Semantics(
          container: true,
          label: col.label,
          child:
              widget.renderCell?.call(row, col, value) ??
              Text(
                value?.toString() ?? '',
                style: col.numeric
                    ? const TextStyle(
                        fontFeatures: [FontFeature.tabularFigures()],
                      )
                    : null,
              ),
        ),
      );
    }

    final border = Border(bottom: BorderSide(color: c.border));
    return DefaultTextStyle(
      style: TextStyle(color: c.foreground, fontSize: 14, height: 1.5),
      child: LayoutBuilder(
        builder: (context, box) => Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PScrollArea(
              label: widget._label ?? t('table.label'),
              axis: PScrollAxis.horizontal,
              maxHeight: double.infinity,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minWidth: box.hasBoundedWidth ? box.maxWidth : 0,
                ),
                child: Table(
                  defaultColumnWidth: const IntrinsicColumnWidth(flex: 1),
                  defaultVerticalAlignment: TableCellVerticalAlignment.middle,
                  children: [
                    TableRow(
                      decoration: BoxDecoration(
                        color: c.surfaceMuted,
                        border: border,
                      ),
                      children: widget.columns.map(header).toList(),
                    ),
                    for (final (_, row) in rows)
                      TableRow(
                        key: ValueKey(widget.rowKey(row)),
                        decoration: BoxDecoration(border: border),
                        children: [
                          for (final col in widget.columns) data(row, col),
                        ],
                      ),
                  ],
                ),
              ),
            ),
            if (rows.isEmpty)
              Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(border: border),
                child: widget.empty,
              ),
          ],
        ),
      ),
    );
  }
}

class _EmptyLabel extends StatelessWidget {
  const _EmptyLabel();

  @override
  Widget build(BuildContext context) =>
      Text(PuniyuLocalizations.of(context).t('table.empty'));
}
