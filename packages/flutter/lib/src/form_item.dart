import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'form.dart';

typedef FieldMessage = String Function(PuniyuLocalizations);

abstract interface class LocalizedField {
  FieldMessage? get validationMessage;
}

abstract interface class PFieldControl {
  String get value;
  bool get disabled;
  String? get validationError;
  void focus();
  void reset();
}

class PFormItem extends StatefulWidget {
  const PFormItem({
    super.key,
    required this.name,
    required this.label,
    required this.child,
    this.required = false,
    this.help,
    this.error,
    this.validator,
    this.caption,
  });
  final String name, label;
  final bool required;
  final String? help, error, caption;
  final FutureOr<String?> Function(String)? validator;
  final Widget child;
  static PFormItemState? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_ItemScope>()?.state;
  @override
  PFormItemState createState() => PFormItemState();
}

class _ItemScope extends InheritedWidget {
  const _ItemScope(
    this.state,
    this.error,
    this.label,
    this.description, {
    required super.child,
  });
  final PFormItemState state;
  final String? error, description;
  final String label;
  @override
  bool updateShouldNotify(_ItemScope oldWidget) =>
      state != oldWidget.state ||
      error != oldWidget.error ||
      label != oldWidget.label ||
      description != oldWidget.description;
}

class PFormItemState extends State<PFormItem> {
  PFormState? _form;
  PFieldControl? _control;
  PFieldControl? get control => _control;
  int _version = 0;
  FieldMessage? _message;
  String? get error => widget.error?.isNotEmpty == true
      ? widget.error
      : _message?.call(PuniyuLocalizations.of(context));
  String? get description => error ?? widget.help;
  Future<bool>? _pending;
  String? _pendingValue;
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final form = PForm.maybeOf(context);
    if (form != _form) {
      _form?.unregister(this);
      _form = form;
      form?.register(this);
      _cancel();
    }
  }

  @override
  void didUpdateWidget(PFormItem oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.name != oldWidget.name ||
        widget.required != oldWidget.required ||
        widget.error != oldWidget.error) {
      _cancel();
      _message = null;
    } else if (widget.label != oldWidget.label && _pending != null) {
      _cancel();
    }
  }

  @override
  void dispose() {
    _version++;
    _form?.unregister(this);
    super.dispose();
  }

  void detach(PFieldControl field) {
    if (_control == field) {
      _control = null;
      _cancel();
    }
  }

  void attach(PFieldControl next) {
    if (_control != next) {
      _message = null;
      _control = next;
      _cancel();
    }
  }

  void _cancel() {
    _version++;
    _pending = null;
    _form?.invalidate();
  }

  void clearValidate() {
    _cancel();
    if (_message != null) setState(() => _message = null);
  }

  void changed() {
    clearValidate();
    unawaited(validate());
  }

  void invalidate() {
    _cancel();
    final version = _version;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _version == version) clearValidate();
    });
  }

  Future<bool> validate() {
    final field = _control;
    final value = field?.value ?? '';
    if (_pending != null && _pendingValue == value) return _pending!;
    final version = ++_version;
    _pendingValue = value;
    Future<bool> check() async {
      FieldMessage? result;
      if (field?.disabled != true) {
        if (widget.error?.isNotEmpty == true) return false;
        try {
          if (widget.required && value.trim().isEmpty) {
            result = (l) => l.t('form.required', {'label': widget.label});
          } else {
            final custom = await widget.validator?.call(value);
            if (custom != null && custom.isNotEmpty) result = (_) => custom;
          }
        } catch (_) {
          result = (l) => l.t('form.failed');
        }
        if (result == null) {
          if (field case LocalizedField localized) {
            result = localized.validationMessage;
          } else if (field?.validationError case final text?) {
            result = (_) => text;
          }
        }
      }
      if (!mounted || version != _version || value != (field?.value ?? ''))
        return false;
      if (result != _message) setState(() => _message = result);
      return result == null;
    }

    return _pending = check().whenComplete(() {
      if (version == _version) _pending = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 6,
      children: [
        GestureDetector(
          excludeFromSemantics: true,
          onTap: () => control?.focus(),
          child: Wrap(
            alignment: WrapAlignment.spaceBetween,
            children: [
              Text.rich(
                TextSpan(
                  text: widget.label,
                  children: [
                    if (widget.required)
                      TextSpan(
                        text: ' *',
                        style: TextStyle(color: c.dangerForeground),
                      ),
                  ],
                ),
                style:
                    Sakura.textStyle(
                      context,
                      size: SakuraTypography.body.size,
                      height: SakuraTypography.body.height,
                    ).copyWith(
                      color: c.foreground,
                      fontWeight: SakuraTypography.labelWeight,
                    ),
              ),
              if (widget.caption case final caption?)
                Text(
                  caption,
                  style: SakuraTypography.smallLabel
                      .of(context)
                      .copyWith(color: c.foregroundSecondary),
                ),
            ],
          ),
        ),
        _ItemScope(this, error, widget.label, description, child: widget.child),
        if (description case final text?)
          Semantics(
            liveRegion: true,
            child: Container(
              padding: error == null
                  ? null
                  : const EdgeInsets.symmetric(
                      horizontal: SakuraSpacing.sm,
                      vertical: SakuraSpacing.xs,
                    ),
              decoration: error == null
                  ? null
                  : BoxDecoration(
                      color: c.dangerBackground,
                      borderRadius: BorderRadius.circular(SakuraRadius.sm),
                    ),
              child: Text(
                text,
                style: SakuraTypography.smallLabel
                    .of(context)
                    .copyWith(
                      color: error == null
                          ? c.foregroundSecondary
                          : c.dangerForeground,
                    ),
              ),
            ),
          ),
      ],
    );
  }
}
