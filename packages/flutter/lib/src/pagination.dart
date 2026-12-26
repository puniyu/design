import 'dart:ui' show SemanticsRole;
import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'package:puniyu_i18n/puniyu_i18n.dart';

import 'button.dart';
import 'navigation.dart';

class PPagination extends StatefulWidget {
  const PPagination({
    super.key,
    required this.total,
    required this.value,
    required this.onChanged,
    this.pageSize = 10,
    this.disabled = false,
    String? label,
  }) : _label = label;
  final int total, pageSize, value;
  final ValueChanged<int> onChanged;
  final bool disabled;
  final String? _label;
  String get label =>
      _label ?? PuniyuLocalizations.fallback.t('pagination.label');
  int get count => total <= 0 ? 1 : 1 + (total - 1) ~/ math.max(1, pageSize);
  int get page => value.clamp(1, count);
  @override
  State<PPagination> createState() => _PPaginationState();
}

class _PPaginationState extends State<PPagination> {
  void normalize() {
    if (widget.value != widget.page) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && widget.value != widget.page)
          widget.onChanged(widget.page);
      });
    }
  }

  @override
  void initState() {
    super.initState();
    normalize();
  }

  @override
  void didUpdateWidget(PPagination oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value || widget.page != oldWidget.page)
      normalize();
  }

  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final page = widget.page, count = widget.count;
    final start = math.max(1, math.min(page - 2, count - 4));
    Widget button(
      int target,
      String text,
      String label, {
      bool number = false,
    }) {
      final VoidCallback? activate =
          widget.disabled || target < 1 || target > count
          ? null
          : () {
              if (target != widget.value) widget.onChanged(target);
            };
      if (!number)
        return PButton.icon(
          key: ValueKey(text),
          label: label,
          icon: Icon(target < page ? Icons.chevron_left : Icons.chevron_right),
          variant: PButtonVariant.ghost,
          onPressed: activate,
        );
      return NavigationButton(
        key: ValueKey(text),
        selected: target == page,
        onPressed: activate,
        child: Text(text, semanticsLabel: label),
      );
    }

    return Semantics(
      role: SemanticsRole.navigation,
      explicitChildNodes: true,
      container: true,
      label: widget._label ?? t('pagination.label'),
      child: Wrap(
        spacing: SakuraSpacing.xs,
        runSpacing: SakuraSpacing.xs,
        children: [
          button(page - 1, '‹', t('common.previous')),
          for (var n = start; n <= math.min(count, start + 4); n++)
            button(
              n,
              '$n',
              t('pagination.page', {'page': n, 'total': count}),
              number: true,
            ),
          button(page + 1, '›', t('common.next')),
        ],
      ),
    );
  }
}
