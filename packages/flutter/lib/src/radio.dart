import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'toggle.dart';

class PRadio<T> extends StatefulWidget {
  const PRadio({
    super.key,
    required this.value,
    required this.label,
    this.size = PSize.md,
    this.disabled = false,
    this.segmented = false,
    this.focusNode,
  });
  final T value;
  final String label;
  final PSize size;
  final bool disabled;
  final bool segmented;
  final FocusNode? focusNode;
  @override
  State<PRadio<T>> createState() => _PRadioState<T>();
}

class _PRadioState<T> extends State<PRadio<T>> {
  final node = FocusNode();
  @override
  void dispose() {
    node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final registry = RadioGroup.maybeOf<T>(context);
    final enabled = !widget.disabled && registry != null;
    return MergeSemantics(
      child: RawRadio<T>(
        value: widget.value,
        mouseCursor: WidgetStatePropertyAll(
          enabled ? SystemMouseCursors.click : SystemMouseCursors.forbidden,
        ),
        toggleable: false,
        focusNode: widget.focusNode ?? node,
        autofocus: false,
        groupRegistry: registry,
        enabled: enabled,
        builder: (context, state) => ToggleVisual(
          label: widget.label,
          size: widget.size,
          selected: registry?.groupValue == widget.value,
          disabled: !enabled,
          radio: true,
          segmented: widget.segmented,
          focused: state.states.contains(WidgetState.focused),
          hovered: state.states.contains(WidgetState.hovered),
          pressed: state.states.contains(WidgetState.pressed),
        ),
      ),
    );
  }
}
