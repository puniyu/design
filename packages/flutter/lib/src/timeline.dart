import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

class PTimelineItem {
  const PTimelineItem({required this.label, this.time});
  final String label;
  final String? time;
}

class PTimeline<T extends PTimelineItem> extends StatelessWidget {
  const PTimeline({super.key, required this.items, this.renderItem});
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
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final (index, item) in items.indexed)
              Semantics(
                container: true,
                role: SemanticsRole.listItem,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    if (index < items.length - 1)
                      PositionedDirectional(
                        start: 5,
                        top: 12,
                        bottom: -8,
                        width: 2,
                        child: ColoredBox(color: c.border),
                      ),
                    PositionedDirectional(
                      start: 0,
                      top: 5,
                      child: Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: c.accentForeground,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsetsDirectional.only(
                        start: 24,
                        bottom: index < items.length - 1 ? 16 : 0,
                      ),
                      child:
                          renderItem?.call(item, index) ??
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (item.time?.isNotEmpty ?? false)
                                Text(
                                  item.time!,
                                  style: TextStyle(
                                    color: c.foregroundSecondary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              Text(item.label),
                            ],
                          ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
