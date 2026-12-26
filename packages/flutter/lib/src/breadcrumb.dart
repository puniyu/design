import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'navigation.dart';

class PBreadcrumbItem {
  const PBreadcrumbItem({required this.label, this.href});
  final String label;
  final String? href;
}

class PBreadcrumb extends StatelessWidget {
  const PBreadcrumb({
    super.key,
    required this.items,
    this.separator = const Text('/'),
    this.label = '面包屑',
    this.onNavigate,
    this.itemBuilder,
  });
  final List<PBreadcrumbItem> items;
  final Widget separator;
  final String label;
  final ValueChanged<String>? onNavigate;
  final Widget Function(PBreadcrumbItem, int)? itemBuilder;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    return Semantics(
      role: SemanticsRole.navigation,
      explicitChildNodes: true,
      container: true,
      label: label,
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: c.foregroundSecondary,
          fontSize: 14,
          height: 1.5,
        ),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          children: [
            for (final (index, item) in items.indexed) ...[
              if (index > 0) ExcludeSemantics(child: separator),
              if (index == items.length - 1)
                Semantics(
                  selected: true,
                  child: Text(
                    item.label,
                    style: TextStyle(
                      color: c.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                itemBuilder?.call(item, index) ??
                    (item.href == null
                        ? Text(item.label)
                        : NavigationButton(
                            link: true,
                            secondary: true,
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              if (onNavigate != null) {
                                onNavigate!(item.href!);
                              } else {
                                Navigator.of(context).pushNamed(item.href!);
                              }
                            },
                            child: Text(item.label),
                          )),
            ],
          ],
        ),
      ),
    );
  }
}
