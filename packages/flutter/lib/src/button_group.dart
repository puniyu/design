import 'package:material_ui/material_ui.dart';

class PButtonGroup extends StatelessWidget {
  const PButtonGroup({super.key, required this.children, this.label});
  final List<Widget> children;
  final String? label;
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    explicitChildNodes: true,
    label: label,
    child: Wrap(spacing: 4, runSpacing: 4, children: children),
  );
}
