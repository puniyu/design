import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PDescriptionItem {
  const PDescriptionItem({required this.label, required this.value});
  final String label;
  final Object value;
}

class PDescriptions<T extends PDescriptionItem> extends StatelessWidget {
  const PDescriptions({super.key, required this.items, this.renderItem});
  final List<T> items;
  final Widget Function(T item, int index)? renderItem;

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      child: DefaultTextStyle(
        style: SakuraTypography.body.of(context).copyWith(color: c.foreground),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, item) in items.indexed)
              Semantics(
                container: true,
                role: SemanticsRole.listItem,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: SakuraSpacing.sm,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.label,
                          style: TextStyle(color: c.foregroundSecondary),
                        ),
                      ),
                      const SizedBox(width: SakuraSpacing.md),
                      Expanded(
                        flex: 2,
                        child:
                            renderItem?.call(item, index) ??
                            Text(item.value.toString()),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
