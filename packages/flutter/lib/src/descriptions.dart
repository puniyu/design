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
        style: Sakura.textStyle(
          context,
          size: 14,
          height: 1.5,
        ).copyWith(color: c.foreground, fontWeight: FontWeight.w400),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final (index, item) in items.indexed)
              Semantics(
                container: true,
                role: SemanticsRole.listItem,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          item.label,
                          style: TextStyle(color: c.foregroundSecondary),
                        ),
                      ),
                      const SizedBox(width: 12),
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
