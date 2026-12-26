part of 'cron.dart';

Widget _choice(String label, bool selected, VoidCallback? onPressed) => PButton(
  size: PSize.sm,
  variant: selected ? PButtonVariant.primary : PButtonVariant.secondary,
  onPressed: onPressed,
  child: Semantics(selected: selected, child: Text(label)),
);

enum _Mode {
  every('每值'),
  single('指定'),
  range('范围'),
  interval('间隔'),
  multiple('多选');

  const _Mode(this.label);
  final String label;
}

class _CronEditor extends StatefulWidget {
  const _CronEditor({
    super.key,
    required this.field,
    required this.token,
    required this.replace,
    required this.onApply,
    required this.onCancel,
  });
  final _Field field;
  final String token;
  final String Function(String) replace;
  final ValueChanged<String> onApply;
  final VoidCallback onCancel;
  @override
  State<_CronEditor> createState() => _CronEditorState();
}

class _CronEditorState extends State<_CronEditor> {
  _Mode? _mode;
  bool _bounded = false;
  final _selected = <int>{};
  late final _start = TextEditingController(text: '${widget.field.$2}');
  late final _end = TextEditingController(text: '${widget.field.$3}');
  final _step = TextEditingController(text: '1');

  @override
  void initState() {
    super.initState();
    final token = widget.token;
    if (_PCronState._tokenError(widget.field, token) != null) return;
    final match = _PCronState._part.firstMatch(token);
    if (match == null) {
      final list = token.split(',').map(int.tryParse).toList();
      if (list.contains(null)) return;
      _selected.addAll(list.cast<int>());
      _mode = _Mode.multiple;
    } else {
      if (match[1] != '*') _start.text = match[1]!;
      if (match[2] != null) {
        _end.text = match[2]!;
        _bounded = true;
      }
      if (match[3] != null) {
        _step.text = match[3]!;
        _mode = _Mode.interval;
      } else if (_bounded) {
        _mode = _Mode.range;
      } else if (token == '*') {
        _mode = _Mode.every;
      } else {
        _mode = _Mode.single;
        _selected.add(int.parse(token));
      }
    }
  }

  @override
  void dispose() {
    _start.dispose();
    _end.dispose();
    _step.dispose();
    super.dispose();
  }

  bool get _range =>
      _mode == _Mode.range || (_mode == _Mode.interval && _bounded);
  List<TextEditingController> get _active => [
    if (_range || _mode == _Mode.single) _start,
    if (_range) _end,
    if (_mode == _Mode.interval) _step,
  ];
  String get _draft {
    final range = '${_start.text}-${_end.text}';
    return switch (_mode) {
      null => widget.token,
      _Mode.every => '*',
      _Mode.single => _start.text,
      _Mode.range => range,
      _Mode.interval => '${_bounded ? range : '*'}/${_step.text}',
      _Mode.multiple => (_selected.toList()..sort()).join(','),
    };
  }

  Widget _number(String label, TextEditingController controller) {
    final c = Sakura.of(context);
    return SizedBox(
      width: 116,
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        style: Sakura.textStyle(
          context,
          size: 14,
          height: 1.5,
        ).copyWith(color: c.foreground),
        decoration: InputDecoration(
          labelText: label,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: c.borderControl),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(color: c.focus, width: 2),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final (name, min, max) = widget.field;
    final caption = Sakura.textStyle(
      context,
      size: 12,
      height: 1.5,
    ).copyWith(color: c.foregroundSecondary);
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        if (event is! KeyDownEvent ||
            event.logicalKey != LogicalKeyboardKey.escape ||
            _active.any((v) => !v.value.composing.isCollapsed))
          return KeyEventResult.ignored;
        widget.onCancel();
        return KeyEventResult.handled;
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: c.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: c.border),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 12,
          children: [
            Text(
              '编辑$name · $min–$max${name == '星期' ? '（0 和 7 均为周日）' : ''}',
              style: caption,
            ),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final mode in _Mode.values)
                  _choice(
                    mode.label,
                    mode == _mode,
                    () => setState(() => _mode = mode),
                  ),
              ],
            ),
            if (_mode == null)
              Text('保留原值 ${widget.token}，请选择模式替换', style: caption),
            if (_mode == _Mode.interval)
              PCheckbox(
                value: _bounded,
                label: '限定范围',
                onChanged: (v) => setState(() => _bounded = v),
              ),
            if (_active.isNotEmpty)
              Wrap(
                spacing: 8,
                runSpacing: 12,
                children: [
                  if (_range || _mode == _Mode.single)
                    _number(_range ? '起始值' : '数值', _start),
                  if (_range) _number('结束值', _end),
                  if (_mode == _Mode.interval) _number('步长', _step),
                ],
              ),
            if (_mode == _Mode.multiple)
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var n = min; n <= max; n++)
                    _choice(
                      '$n',
                      _selected.contains(n),
                      () => setState(() {
                        if (!_selected.remove(n)) _selected.add(n);
                      }),
                    ),
                ],
              ),
            ListenableBuilder(
              listenable: Listenable.merge(_active),
              builder: (context, _) {
                final composing = _active.any(
                  (v) => !v.value.composing.isCollapsed,
                );
                final token = _draft;
                final error = _mode == null || composing
                    ? null
                    : _active.any((v) => !RegExp(r'^[0-9]+$').hasMatch(v.text))
                    ? '请输入非负整数'
                    : _selected.isEmpty && _mode == _Mode.multiple
                    ? '请至少选择一个值'
                    : _PCronState._tokenError(widget.field, token);
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Semantics(
                      liveRegion: true,
                      child: Text(
                        '预览 ${widget.replace(token)}',
                        style: caption,
                      ),
                    ),
                    if (error != null)
                      Semantics(
                        liveRegion: true,
                        child: Text(
                          error,
                          style: caption.copyWith(color: c.dangerForeground),
                        ),
                      ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        PButton(
                          onPressed: _mode == null || composing || error != null
                              ? null
                              : () => widget.onApply(widget.replace(token)),
                          child: const Text('应用'),
                        ),
                        PButton(
                          variant: PButtonVariant.secondary,
                          onPressed: widget.onCancel,
                          child: const Text('取消'),
                        ),
                      ],
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
