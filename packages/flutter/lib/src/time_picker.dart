import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'picker_button.dart';

int? _parse(String? text) {
  if (text == null ||
      !RegExp(r'^(?:[01]\d|2[0-3]):[0-5]\d(?::[0-5]\d)?$').hasMatch(text))
    return null;
  final p = text.split(':').map(int.parse).toList();
  return p[0] * 3600 + p[1] * 60 + (p.length == 3 ? p[2] : 0);
}

String _two(int value) => value.toString().padLeft(2, '0');
String _format(int s, bool precise) =>
    [_two(s ~/ 3600), _two(s ~/ 60 % 60), if (precise) _two(s % 60)].join(':');

String _display(BuildContext context, int seconds, bool precise) {
  final material = MaterialLocalizations.of(context);
  final time = TimeOfDay(hour: seconds ~/ 3600, minute: seconds ~/ 60 % 60);
  final text = material.formatTimeOfDay(
    time,
    alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
  );
  if (!precise) return text;
  final minute = material.formatMinute(time);
  final end = text.lastIndexOf(minute) + minute.length;
  return text.replaceRange(end, end, ':${_two(seconds % 60)}');
}

class PTimePicker extends StatelessWidget {
  const PTimePicker({
    super.key,
    required this.label,
    required this.onChanged,
    this.value = '',
    this.size = PSize.md,
    this.disabled = false,
    this.focusNode,
    this.min,
    this.max,
    this.step = 60,
  }) : assert(step > 0);
  final String label, value;
  final ValueChanged<String>? onChanged;
  final PSize size;
  final bool disabled;
  final FocusNode? focusNode;
  final String? min, max;
  final int step;
  @override
  Widget build(BuildContext context) {
    final first = _parse(min) ?? 0;
    final last = _parse(max) ?? 86399;
    final precise =
        step % 60 != 0 || first % 60 != 0 || (_parse(value) ?? 0) % 60 != 0;
    final seconds = _parse(value);
    final display = seconds == null
        ? PuniyuLocalizations.of(context).t('time.label')
        : _display(context, seconds, precise);
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ExcludeSemantics(
          child: Text(
            label,
            style: Sakura.textStyle(
              context,
              size: SakuraTypography.body.size,
              height: SakuraTypography.body.height,
            ).copyWith(color: Sakura.of(context).foreground),
          ),
        ),
        const SizedBox(height: 6),
        Semantics(
          label: label,
          child: PickerButton(
            size: size,
            focusNode: focusNode,
            icon: Icons.access_time,
            disabled: disabled || step <= 0,
            onPressed: onChanged == null
                ? null
                : () async {
                    final result = await showDialog<String>(
                      context: context,
                      builder: (context) => _TimeDialog(
                        first: first,
                        last: last,
                        step: step,
                        precise: precise,
                        selected: _parse(value),
                        label: label,
                      ),
                    );
                    if (result == null || !context.mounted) return;
                    final current = context.widget as PTimePicker;
                    if (current.disabled ||
                        current.value != value ||
                        current.min != min ||
                        current.max != max ||
                        current.step != step)
                      return;
                    if (result != value) current.onChanged?.call(result);
                  },
            child: Text(display),
          ),
        ),
      ],
    );
  }
}

class _TimeDialog extends StatefulWidget {
  const _TimeDialog({
    required this.first,
    required this.last,
    required this.step,
    required this.precise,
    required this.selected,
    required this.label,
  });
  final int first, last, step;
  final int? selected;
  final bool precise;
  final String label;
  @override
  State<_TimeDialog> createState() => _TimeDialogState();
}

class _TimeDialogState extends State<_TimeDialog> {
  late final count = (widget.last - widget.first) % 86400 ~/ widget.step + 1;
  late final start =
      (((widget.selected ?? widget.first) - widget.first) %
      86400 ~/
      widget.step);
  double get extent => (MediaQuery.textScalerOf(context).scale(16) * 1.5 + 24)
      .clamp(48, double.infinity);
  late final scroll = ScrollController(
    initialScrollOffset: start < count ? start * extent : 0,
  );
  @override
  void dispose() {
    scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);

    return AlertDialog(
      backgroundColor: c.surfaceRaised,
      title: Text(widget.label),
      content: SizedBox(
        width: 260,
        height: (extent * count + 2 * SakuraSpacing.xs).clamp(0, 320),
        child: ListView.builder(
          controller: scroll,
          itemExtent: extent,
          padding: const EdgeInsets.all(SakuraSpacing.xs),
          itemCount: count,
          itemBuilder: (context, i) {
            final seconds = (widget.first + i * widget.step) % 86400;
            final text = _format(seconds, widget.precise);
            final selected = widget.selected == seconds;
            return Semantics(
              selected: selected,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 2),
                child: TextButton(
                  clipBehavior: Clip.none,
                  autofocus: i == (start < count ? start : 0),
                  style:
                      TextButton.styleFrom(
                        foregroundColor: selected
                            ? c.primaryForeground
                            : c.foreground,
                        overlayColor: Colors.transparent,
                        shape: const RoundedRectangleBorder(
                          borderRadius: Sakura.radius,
                        ),
                      ).copyWith(
                        backgroundBuilder: buttonFocusBuilder(c.focus),
                        backgroundColor: WidgetStateProperty.resolveWith((
                          states,
                        ) {
                          if (states.contains(WidgetState.pressed))
                            return selected ? c.primaryActive : c.surfaceActive;
                          if (states.contains(WidgetState.hovered))
                            return selected ? c.primaryHover : c.surfaceHover;
                          return selected ? c.primary : Colors.transparent;
                        }),
                      ),
                  onPressed: () => Navigator.pop(context, text),
                  child: Text(_display(context, seconds, widget.precise)),
                ),
              ),
            );
          },
        ),
      ),
      actions: [
        PButton(
          variant: PButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
          child: Text(PuniyuLocalizations.of(context).t('common.cancel')),
        ),
      ],
    );
  }
}
