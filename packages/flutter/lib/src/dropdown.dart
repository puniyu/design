import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'overlay/popup.dart';

class PDropdownItem {
  const PDropdownItem({
    required this.label,
    required this.value,
    this.disabled = false,
  });
  final String label, value;
  final bool disabled;
}

class PDropdown extends StatelessWidget {
  const PDropdown({
    super.key,
    required this.child,
    required this.items,
    this.onSelect,
    this.disabled = false,
    this.variant = PButtonVariant.primary,
    this.size = PSize.md,
  });
  final Widget child;
  final bool disabled;
  final PButtonVariant variant;
  final PSize size;
  final List<PDropdownItem> items;
  final ValueChanged<String>? onSelect;
  @override
  Widget build(BuildContext context) => Popup(
    trigger: child,
    disabled: disabled,
    variant: variant,
    size: size,
    menu: true,
    builder: (close) => Semantics(
      role: SemanticsRole.menu,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final item in items)
            Semantics(
              role: SemanticsRole.menuItem,
              child: PButton(
                variant: PButtonVariant.ghost,
                disabled: item.disabled,
                onPressed: () {
                  close();
                  onSelect?.call(item.value);
                },
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(item.label),
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
