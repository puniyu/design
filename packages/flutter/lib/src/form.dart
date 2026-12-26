import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'form_item.dart';

class PForm extends StatefulWidget {
  const PForm({super.key, required this.children, this.onSubmit, this.onReset});
  final List<Widget> children;
  final FutureOr<void> Function(Map<String, String>)? onSubmit;
  final VoidCallback? onReset;
  static PFormState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_FormScope>()?.state;
  @override
  PFormState createState() => PFormState();
}

class _FormScope extends InheritedWidget {
  const _FormScope(this.state, {required super.child});
  final PFormState state;
  @override
  bool updateShouldNotify(_FormScope oldWidget) => state != oldWidget.state;
}

class PFormState extends State<PForm> {
  final _fields = <PFormItemState>{};
  int _version = 0;
  bool _busy = false;
  bool get submitting => _busy;
  void invalidate() => _version++;
  void register(PFormItemState field) {
    if (_fields.add(field)) invalidate();
  }

  void unregister(PFormItemState field) {
    if (_fields.remove(field)) invalidate();
  }

  void clearValidate() {
    invalidate();
    for (final field in _fields) {
      field.clearValidate();
    }
  }

  void reset() {
    clearValidate();
    for (final field in _fields) {
      field.control?.reset();
    }
    widget.onReset?.call();
  }

  Future<bool> validate() async {
    final version = ++_version;
    final fields = _fields.toList();
    final results = await Future.wait(fields.map((f) => f.validate()));
    if (!mounted || version != _version) return false;
    final index = results.indexOf(false);
    if (index < 0) return true;
    fields[index].control?.focus();
    return false;
  }

  Future<void> submit() async {
    if (_busy) return;
    _busy = true;
    try {
      if (await validate() && mounted) {
        await widget.onSubmit?.call({
          for (final f in _fields)
            if (f.control case final control? when !control.disabled)
              f.widget.name: control.value,
        });
      }
    } finally {
      _busy = false;
    }
  }

  @override
  Widget build(BuildContext context) => _FormScope(
    this,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: SakuraSpacing.lg,
      children: widget.children,
    ),
  );
}
