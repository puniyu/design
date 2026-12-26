import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'overlay/popup.dart';

class PTooltip extends StatelessWidget {
  const PTooltip({
    super.key,
    required this.child,
    required this.content,
    this.onPressed,
    this.disabled = false,
    this.variant = PButtonVariant.primary,
    this.size = PSize.md,
  });
  final Widget child;
  final bool disabled;
  final PButtonVariant variant;
  final PSize size;
  final String content;
  final VoidCallback? onPressed;
  @override
  Widget build(BuildContext context) => Popup(
    trigger: child,
    disabled: disabled,
    variant: variant,
    size: size,
    tooltip: content,
    onPressed: onPressed,
    builder: (_) => ExcludeSemantics(child: Text(content)),
  );
}
