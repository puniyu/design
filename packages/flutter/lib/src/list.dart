import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'divider.dart';

class PListItem {
  const PListItem({required this.label});
  final String label;
}

class PList<T extends PListItem> extends StatelessWidget {
  const PList({
    super.key,
    required this.items,
    this.renderItem,
    this.empty = const _EmptyLabel(),
  });
  final List<T> items;
  final Widget Function(T item, int index)? renderItem;
  final Widget empty;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: items.isEmpty ? null : SemanticsRole.list,
      child: DefaultTextStyle(
        style: SakuraTypography.body.of(context).copyWith(color: c.foreground),
        child: items.isEmpty
            ? DefaultTextStyle.merge(
                textAlign: TextAlign.center,
                style: TextStyle(color: c.foregroundSecondary),
                child: empty,
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final (index, item) in items.indexed) ...[
                    if (index > 0) const PDivider(),
                    Semantics(
                      container: true,
                      role: SemanticsRole.listItem,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          vertical: SakuraSpacing.md,
                        ),
                        child:
                            renderItem?.call(item, index) ?? Text(item.label),
                      ),
                    ),
                  ],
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
      Text(PuniyuLocalizations.of(context).t('common.empty'));
}
