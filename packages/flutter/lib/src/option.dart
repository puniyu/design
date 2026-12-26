import 'package:flutter/foundation.dart' show immutable;

@immutable
class POption<T> {
  const POption({
    required this.value,
    required this.label,
    this.disabled = false,
    this.children = const [],
  });

  final T value;
  final String label;
  final bool disabled;
  final List<POption<T>> children;
}
