import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'checkbox.dart';
import 'input.dart';
import 'overlay/composition.dart';

part 'cron_editor.dart';

const _days = [
  'cron.sun',
  'cron.mon',
  'cron.tue',
  'cron.wed',
  'cron.thu',
  'cron.fri',
  'cron.sat',
  'cron.sun',
];

typedef _Field = (String, int, int);

enum PCronPrecision { minute, second }

class PCron extends StatefulWidget {
  const PCron({
    super.key,
    required this.value,
    required this.onChanged,
    this.precision,
    this.size = PSize.md,
    this.disabled = false,
    this.readOnly = false,
    String? label,
  }) : _label = label;
  final String value;
  final String? _label;
  String get label => _label ?? PuniyuLocalizations.fallback.t('cron.label');
  final ValueChanged<String>? onChanged;
  final PCronPrecision? precision;
  final bool disabled, readOnly;
  final PSize size;

  @override
  State<PCron> createState() => _PCronState();
}

class _PCronState extends State<PCron> {
  final _trigger = FocusNode();
  DialogRoute<String>? _route;
  var _detected = PCronPrecision.minute;
  late List<String> _parts;

  @override
  void initState() {
    super.initState();
    _parse();
  }

  @override
  void didUpdateWidget(PCron oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value != oldWidget.value) _parse();
    if (widget.value != oldWidget.value ||
        widget.precision != oldWidget.precision ||
        widget.disabled ||
        widget.readOnly ||
        widget.onChanged == null)
      _dismiss();
  }

  void _parse() {
    final text = widget.value.trim();
    _parts = text.isEmpty ? [] : text.split(RegExp(r'\s+'));
    _detected = switch (_parts.length) {
      0 || 5 => PCronPrecision.minute,
      6 => PCronPrecision.second,
      _ => _detected,
    };
  }

  static const _fields = [
    ('cron.second', 0, 59),
    ('cron.minute', 0, 59),
    ('cron.hour', 0, 23),
    ('cron.day', 1, 31),
    ('cron.month', 1, 12),
    ('cron.weekday', 0, 7),
  ];
  static const _presets = {
    'cron.five': '*/5 * * * *',
    'cron.hourly': '0 * * * *',
    'cron.nine': '0 9 * * *',
    'cron.workdays': '0 9 * * 1-5',
  };
  static final _part = RegExp(r'^(\*|[0-9]+)(?:-([0-9]+))?(?:/([0-9]+))?$');

  static String? _validate(
    BuildContext context,
    List<_Field> fields,
    List<String> parts,
    bool automatic,
  ) {
    final t = PuniyuLocalizations.of(context).t;
    if (parts.length != fields.length) {
      final count = automatic ? t('cron.auto') : fields.length;
      return t('cron.count', {'count': count, 'actual': parts.length});
    }
    for (final (i, field) in fields.indexed) {
      final error = _tokenError(context, field, parts[i]);
      if (error != null) return error;
    }
    return null;
  }

  static String? _tokenError(BuildContext context, _Field field, String token) {
    final t = PuniyuLocalizations.of(context).t;
    final (key, min, max) = field;
    final name = t(key);
    final items = token.split(',');
    for (final item in items) {
      final match = _part.firstMatch(item);
      if (match == null) return t('cron.format', {'name': name});
      if (match[1] == '*') {
        if (items.length != 1 || match[2] != null)
          return t('cron.wildcard', {'name': name});
      } else {
        if (match[2] == null && match[3] != null)
          return t('cron.stepBase', {'name': name});
        final start = int.tryParse(match[1]!);
        final end = int.tryParse(match[2] ?? match[1]!);
        if (start == null ||
            end == null ||
            start < min ||
            start > max ||
            end < min ||
            end > max)
          return t('cron.limits', {'name': name, 'min': min, 'max': max});
        if (start > end) return t('cron.reverse', {'name': name});
      }
      if (match[3] case final text?) {
        final step = int.tryParse(text);
        final width = max - min + 1;
        if (step == null || step < 1 || step > width)
          return t('cron.stepLimits', {'name': name, 'width': width});
      }
    }
    return null;
  }

  static String _summary(
    BuildContext context,
    List<_Field> fields,
    List<String> parts,
  ) {
    final t = PuniyuLocalizations.of(context).t;
    final [minute, hour, day, month, weekday] = parts.sublist(parts.length - 5);
    final second = parts.length == 6 ? parts.first : null;
    final range = weekday.split('-').map(int.tryParse).toList();
    final daily =
        day == '*' &&
        month == '*' &&
        (weekday == '*' ||
            switch (range) {
              [final a?, final b?] => b - a >= 6,
              _ => false,
            });
    if (daily && hour == '*' && (second == null || int.tryParse(second) == 0)) {
      if (minute == '*') return t('cron.eachMinute');
      if (minute.startsWith('*/')) {
        final step = int.parse(minute.substring(2));
        if (step == 1) return t('cron.eachMinute');
        return t(60 % step == 0 ? 'cron.minutes' : 'cron.minuteStep', {
          'n': step,
        });
      }
      if (int.tryParse(minute) == 0) return t('cron.onHour');
    }
    if (daily && hour == '*' && minute == '*' && second != null) {
      if (second == '*') return t('cron.eachSecond');
      if (second.startsWith('*/')) {
        final step = int.parse(second.substring(2));
        if (step == 1) return t('cron.eachSecond');
        return t(60 % step == 0 ? 'cron.seconds' : 'cron.secondStep', {
          'n': step,
        });
      }
    }
    final clock = [hour, minute, ?second].map(int.tryParse);
    if (day == '*' && month == '*' && clock.every((n) => n != null)) {
      final when = daily
          ? t('cron.daily')
          : switch (range) {
              [final n?] => t('cron.weekly', {'day': t(_days[n])}),
              [final a?, final b?] =>
                a == b
                    ? t('cron.weekly', {'day': t(_days[a])})
                    : t('cron.weeklyRange', {
                        'start': t(_days[a]),
                        'end': t(_days[b]),
                      }),
              _ => null,
            };
      if (when != null)
        return t('cron.at', {
          'period': when,
          'time': clock.map((n) => n.toString().padLeft(2, '0')).join(':'),
        });
    }
    return fields.indexed
        .map((e) => '${t(e.$2.$1)} ${parts[e.$1]}')
        .join(' · ');
  }

  bool get _locked =>
      widget.disabled || widget.readOnly || widget.onChanged == null;

  void _dismiss() {
    final route = _route;
    _route = null;
    if (route == null) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (route.isActive) route.navigator!.removeRoute(route);
    });
  }

  @override
  void dispose() {
    _dismiss();
    _trigger.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    if (_locked || _route != null || isComposing) return;
    final fields = _currentFields;
    final content = _CronDialog(
      label: widget._label,
      size: widget.size,
      value: widget.value,
      fields: fields,
      parts: _parts,
      automatic: widget.precision == null,
    );
    final route = DialogRoute<String>(
      context: context,
      barrierColor: Sakura.of(context).overlay,
      builder: (_) => content,
    );
    _route = route;
    final result = await Navigator.of(context).push(route);
    if (!mounted || _route != route) return;
    _route = null;
    if (!_locked) {
      _trigger.requestFocus();
      if (result != null) widget.onChanged!(result);
    }
  }

  List<_Field> get _currentFields =>
      (widget.precision ?? _detected) == PCronPrecision.second
      ? _fields
      : _fields.sublist(1);

  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final label = widget._label ?? t('cron.label');
    final c = Sakura.of(context);
    final error = _validate(
      context,
      _currentFields,
      _parts,
      widget.precision == null,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: SakuraSpacing.sm,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: Sakura.textStyle(
              context,
              size: SakuraTypography.body.size,
              height: SakuraTypography.body.height,
            ).copyWith(color: c.foreground),
          ),
        ),
        Semantics(
          hint: error,
          child: PInput(
            value: widget.value,
            label: label,
            size: widget.size,
            disabled: widget.disabled || widget.onChanged == null,
            readOnly: widget.readOnly,
            invalid: error != null,
            onChanged: _locked ? null : widget.onChanged,
            suffix: TextFieldTapRegion(
              child: PButton.icon(
                focusNode: _trigger,
                label: t('cron.edit', {'name': label}),
                size: widget.size,
                variant: PButtonVariant.ghost,
                icon: const Icon(Icons.schedule),
                onPressed: _locked ? null : _open,
              ),
            ),
          ),
        ),
        if (error != null)
          Semantics(
            liveRegion: true,
            child: Text(
              error,
              style: Sakura.textStyle(
                context,
                size: SakuraTypography.caption.size,
                height: SakuraTypography.caption.height,
              ).copyWith(color: c.dangerForeground),
            ),
          ),
      ],
    );
  }
}

class _CronDialog extends StatefulWidget {
  const _CronDialog({
    required this.label,
    required this.size,
    required this.value,
    required this.fields,
    required this.parts,
    required this.automatic,
  });
  final String? label;
  final String value;
  final PSize size;
  final List<_Field> fields;
  final List<String> parts;
  final bool automatic;
  @override
  State<_CronDialog> createState() => _CronDialogState();
}

class _CronDialogState extends State<_CronDialog> {
  int? _editing;
  void _finish([String? result]) {
    if (ModalRoute.isCurrentOf(context) == true)
      Navigator.of(context).pop(result);
  }

  @override
  Widget build(BuildContext context) {
    final t = PuniyuLocalizations.of(context).t;
    final label = widget.label ?? t('cron.label');
    final c = Sakura.of(context);
    final fields = widget.fields;
    final error = _PCronState._validate(
      context,
      fields,
      widget.parts,
      widget.automatic,
    );
    final matched = fields.length == widget.parts.length;
    final withSecond = fields.length == 6;
    final caption = Sakura.textStyle(
      context,
      size: SakuraTypography.caption.size,
      height: SakuraTypography.caption.height,
    );
    final hint = fields.map((f) => '${t(f.$1)} ${f.$2}–${f.$3}').join(' · ');
    return Actions(
      actions: {
        DismissIntent: CallbackAction<DismissIntent>(
          onInvoke: (_) {
            if (!isComposing) _finish();
            return null;
          },
        ),
      },
      child: Dialog(
        backgroundColor: c.surfaceRaised,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(SakuraSpacing.lg),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(SakuraRadius.lg),
          side: BorderSide(color: c.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SakuraSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: SakuraSpacing.md,
              children: [
                Wrap(
                  spacing: SakuraSpacing.sm,
                  runSpacing: SakuraSpacing.sm,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      namesRoute: true,
                      child: Text(
                        label,
                        style:
                            Sakura.textStyle(
                              context,
                              size: SakuraTypography.component.size,
                              height: SakuraTypography.component.height,
                            ).copyWith(
                              color: c.foreground,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: SakuraSpacing.sm,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.brandSubtle,
                        borderRadius: Sakura.radius,
                      ),
                      child: Text(
                        withSecond
                            ? t('cron.secondPrecision')
                            : t('cron.minutePrecision'),
                        style: caption.copyWith(color: c.foreground),
                      ),
                    ),
                  ],
                ),
                Text(
                  widget.value,
                  style: caption.copyWith(color: c.foreground),
                ),
                Text(
                  error ?? _PCronState._summary(context, fields, widget.parts),
                  style: caption.copyWith(
                    color: error != null ? c.dangerForeground : c.foreground,
                  ),
                ),
                Text(
                  hint,
                  style: caption.copyWith(color: c.foregroundSecondary),
                ),
                Wrap(
                  spacing: SakuraSpacing.sm,
                  runSpacing: SakuraSpacing.sm,
                  children: [
                    for (final (i, field) in fields.indexed)
                      _choice(
                        '${t(field.$1)} ${matched ? widget.parts[i] : '—'}',
                        _editing == i,
                        !matched ? null : () => setState(() => _editing = i),
                      ),
                  ],
                ),
                if (_editing case final index?)
                  _CronEditor(
                    key: ValueKey(index),
                    field: fields[index],
                    token: widget.parts[index],
                    replace: (token) {
                      final match = RegExp(r'\S+')
                          .allMatches(widget.value)
                          .elementAt(index);
                      return widget.value.replaceRange(
                        match.start,
                        match.end,
                        token,
                      );
                    },
                    onApply: _finish,
                    onCancel: _finish,
                  ),
                Wrap(
                  spacing: SakuraSpacing.sm,
                  runSpacing: SakuraSpacing.sm,
                  children: [
                    for (final preset in _PCronState._presets.entries)
                      PButton(
                        size: widget.size,
                        variant: PButtonVariant.secondary,
                        onPressed: () =>
                            _finish('${withSecond ? '0 ' : ''}${preset.value}'),
                        child: Text(t(preset.key)),
                      ),
                  ],
                ),
                if (_editing == null)
                  PButton(
                    variant: PButtonVariant.ghost,
                    onPressed: _finish,
                    child: Text(t('common.cancel')),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
