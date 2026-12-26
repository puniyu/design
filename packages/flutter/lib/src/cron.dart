import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'checkbox.dart';
import 'input.dart';
import 'overlay/composition.dart';

part 'cron_editor.dart';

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
    this.label = 'Cron 表达式',
  });
  final String value, label;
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
    ('秒', 0, 59),
    ('分钟', 0, 59),
    ('小时', 0, 23),
    ('日', 1, 31),
    ('月', 1, 12),
    ('星期', 0, 7),
  ];
  static const _presets = {
    '每5分钟': '*/5 * * * *',
    '每小时': '0 * * * *',
    '每天9点': '0 9 * * *',
    '工作日9点': '0 9 * * 1-5',
  };
  static final _part = RegExp(r'^(\*|[0-9]+)(?:-([0-9]+))?(?:/([0-9]+))?$');

  String? _validate(List<_Field> fields) {
    if (_parts.length != fields.length) {
      final count = widget.precision == null ? '5 或 6' : fields.length;
      return '请输入 $count 个字段，用空格分隔';
    }
    for (final (i, field) in fields.indexed) {
      final error = _tokenError(field, _parts[i]);
      if (error != null) return error;
    }
    return null;
  }

  static String? _tokenError(_Field field, String token) {
    final (name, min, max) = field;
    final items = token.split(',');
    for (final item in items) {
      final match = _part.firstMatch(item);
      if (match == null) return '$name字段格式错误';
      if (match[1] == '*') {
        if (items.length != 1 || match[2] != null)
          return '$name字段的 * 只能单独使用或指定步长';
      } else {
        if (match[2] == null && match[3] != null) return '$name字段只能为 * 或范围指定步长';
        final start = int.tryParse(match[1]!);
        final end = int.tryParse(match[2] ?? match[1]!);
        if (start == null ||
            end == null ||
            start < min ||
            start > max ||
            end < min ||
            end > max)
          return '$name字段应在 $min–$max 之间';
        if (start > end) return '$name字段的起始值不能大于结束值';
      }
      if (match[3] case final text?) {
        final step = int.tryParse(text);
        final width = max - min + 1;
        if (step == null || step < 1 || step > width)
          return '$name字段的步长应在 1–$width 之间';
      }
    }
    return null;
  }

  String _summary(List<_Field> fields) {
    final [minute, hour, day, month, weekday] = _parts.sublist(
      _parts.length - 5,
    );
    final second = _parts.length == 6 ? _parts.first : null;
    final range = weekday.split('-').map(int.tryParse).toList();
    final daily =
        day == '*' &&
        month == '*' &&
        (weekday == '*' ||
            (range.length == 2 && range.first == 0 && range.last == 7));
    if (daily && hour == '*' && (second == null || int.tryParse(second) == 0)) {
      if (minute == '*') return '每分钟';
      if (minute.startsWith('*/')) {
        final step = int.parse(minute.substring(2));
        return 60 % step == 0 ? '每 $step 分钟' : '每小时从 0 分起，步长 $step 分钟';
      }
      if (int.tryParse(minute) == 0) return '每小时整点';
    }
    if (daily && hour == '*' && minute == '*' && second != null) {
      if (second == '*') return '每秒';
      if (second.startsWith('*/')) {
        final step = int.parse(second.substring(2));
        return 60 % step == 0 ? '每 $step 秒' : '每分钟从 0 秒起，步长 $step 秒';
      }
    }
    final clock = [hour, minute, ?second].map(int.tryParse);
    if (day == '*' && month == '*' && clock.every((n) => n != null)) {
      const days = ['日', '一', '二', '三', '四', '五', '六', '日'];
      final when = daily
          ? '每天'
          : switch (range) {
              [final n?] => '每周${days[n]}',
              [final a?, final b?] => '每周${days[a]}至周${days[b]}',
              _ => null,
            };
      if (when != null)
        return '$when ${clock.map((n) => n.toString().padLeft(2, '0')).join(':')}';
    }
    return fields.indexed.map((e) => '${e.$2.$1} ${_parts[e.$1]}').join(' · ');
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
    final error = _validate(fields);
    final content = _CronDialog(
      label: widget.label,
      size: widget.size,
      value: widget.value,
      fields: fields,
      parts: _parts,
      summary: error ?? _summary(fields),
      invalid: error != null,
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
    final c = Sakura.of(context);
    final error = _validate(_currentFields);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 8,
      children: [
        ExcludeSemantics(
          child: Text(
            widget.label,
            style: Sakura.textStyle(
              context,
              size: 14,
              height: 1.5,
            ).copyWith(color: c.foreground),
          ),
        ),
        Semantics(
          hint: error,
          child: PInput(
            value: widget.value,
            label: widget.label,
            size: widget.size,
            disabled: widget.disabled || widget.onChanged == null,
            readOnly: widget.readOnly,
            invalid: error != null,
            onChanged: _locked ? null : widget.onChanged,
            suffix: TextFieldTapRegion(
              child: PButton.icon(
                focusNode: _trigger,
                label: '打开${widget.label}编辑器',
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
                size: 12,
                height: 1.5,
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
    required this.summary,
    required this.invalid,
  });
  final String label, value, summary;
  final PSize size;
  final List<_Field> fields;
  final List<String> parts;
  final bool invalid;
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
    final c = Sakura.of(context);
    final fields = widget.fields;
    final matched = fields.length == widget.parts.length;
    final withSecond = fields.length == 6;
    final caption = Sakura.textStyle(context, size: 12, height: 1.5);
    final hint = fields.map((f) => '${f.$1} ${f.$2}–${f.$3}').join(' · ');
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
        insetPadding: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: c.border),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 480),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Semantics(
                      header: true,
                      namesRoute: true,
                      child: Text(
                        widget.label,
                        style: Sakura.textStyle(context, size: 16, height: 1.5)
                            .copyWith(
                              color: c.foreground,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: c.brandSubtle,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        withSecond ? '秒级' : '分钟级',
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
                  widget.summary,
                  style: caption.copyWith(
                    color: widget.invalid ? c.dangerForeground : c.foreground,
                  ),
                ),
                Text(
                  hint,
                  style: caption.copyWith(color: c.foregroundSecondary),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final (i, field) in fields.indexed)
                      _choice(
                        '${field.$1} ${matched ? widget.parts[i] : '—'}',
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
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final preset in _PCronState._presets.entries)
                      PButton(
                        size: widget.size,
                        variant: PButtonVariant.secondary,
                        onPressed: () =>
                            _finish('${withSecond ? '0 ' : ''}${preset.value}'),
                        child: Text(preset.key),
                      ),
                  ],
                ),
                if (_editing == null)
                  PButton(
                    variant: PButtonVariant.ghost,
                    onPressed: _finish,
                    child: const Text('取消'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
