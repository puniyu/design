import 'package:material_ui/material_ui.dart';

bool get isComposing {
  final value = primaryFocus?.context
      ?.findAncestorStateOfType<EditableTextState>()
      ?.currentTextEditingValue;
  return value != null &&
      value.isComposingRangeValid &&
      !value.composing.isCollapsed;
}
