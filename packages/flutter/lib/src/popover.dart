import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'overlay/popup.dart';

class PPopover extends StatelessWidget {
  const PPopover({
    super.key,
    required this.child,
    required this.builder,
    this.disabled = false,
    this.variant = PButtonVariant.primary,
    this.size = PSize.md,
  });
  final Widget child;
  final bool disabled;
  final PButtonVariant variant;
  final PSize size;
  final Widget Function(VoidCallback close) builder;
  @override
  Widget build(BuildContext context) => Popup(
    trigger: child,
    disabled: disabled,
    variant: variant,
    size: size,
    builder: builder,
  );
}
