import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'navigation.dart';

class PLink extends StatelessWidget {
  const PLink({
    super.key,
    required this.href,
    required this.child,
    this.onNavigate,
    this.external = false,
    this.disabled = false,
  });
  final String href;
  final Widget child;
  final void Function(String href, bool external)? onNavigate;
  final bool external, disabled;

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final enabled = !disabled && onNavigate != null;
    final color = enabled ? c.link : c.disabledForeground;
    return NavigationButton(
      link: true,
      onPressed: enabled ? () => onNavigate!(href, external) : null,
      child: DefaultTextStyle.merge(
        style: TextStyle(
          color: color,
          decoration: TextDecoration.underline,
          decorationColor: color,
        ),
        child: child,
      ),
    );
  }
}
