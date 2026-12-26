import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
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
    String? label,
    this.onNavigate,
    this.itemBuilder,
  }) : _label = label;
  final List<PBreadcrumbItem> items;
  final Widget separator;
  final String? _label;
  String get label =>
      _label ?? PuniyuLocalizations.fallback.t('navigation.breadcrumb');
  final ValueChanged<String>? onNavigate;
  final Widget Function(PBreadcrumbItem, int)? itemBuilder;
  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final c = Sakura.of(context);
    return Semantics(
      role: SemanticsRole.navigation,
      explicitChildNodes: true,
      container: true,
      label: _label ?? t('navigation.breadcrumb'),
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: c.foregroundSecondary,
          fontSize: SakuraTypography.body.size,
          height: SakuraTypography.body.height,
        ),
        child: Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: SakuraSpacing.sm,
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
