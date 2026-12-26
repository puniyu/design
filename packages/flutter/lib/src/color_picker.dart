import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'picker_button.dart';

final _hex = RegExp(r'^#[0-9a-fA-F]{6}$');

class PColorPicker extends StatelessWidget {
  const PColorPicker({
    super.key,
    required this.label,
    required this.onChanged,
    this.value = '#000000',
    this.size = PSize.md,
    this.disabled = false,
    this.focusNode,
  });
  final String label, value;
  final ValueChanged<String>? onChanged;
  final PSize size;
  final bool disabled;
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) {
    final display = _hex.hasMatch(value) ? value.toLowerCase() : '#000000';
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
          value: display,
          child: PickerButton(
            size: size,
            focusNode: focusNode,
            icon: Icons.palette_outlined,
            disabled: disabled,
            onPressed: onChanged == null
                ? null
                : () async {
                    final result = await showDialog<String>(
                      context: context,
                      builder: (context) =>
                          _ColorDialog(value: display, label: label),
                    );
                    if (result == null || !context.mounted) return;
                    final current = context.widget as PColorPicker;
                    if (current.disabled || current.value != value) return;
                    if (result != display) current.onChanged?.call(result);
                  },
            child: Opacity(
              opacity: disabled || onChanged == null ? .5 : 1,
              child: Container(
                width: 48,
                height: size.heightOf(context) - 14,
                decoration: BoxDecoration(
                  color: Color(
                    0xff000000 | int.parse(display.substring(1), radix: 16),
                  ),
                  borderRadius: BorderRadius.circular(SakuraRadius.xs),
                  border: Border.all(color: Sakura.of(context).borderControl),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _ColorDialog extends StatefulWidget {
  const _ColorDialog({required this.value, required this.label});
  final String value, label;
  @override
  State<_ColorDialog> createState() => _ColorDialogState();
}

class _ColorDialogState extends State<_ColorDialog> {
  late final input = TextEditingController(text: widget.value);
  late int rgb = int.parse(widget.value.substring(1), radix: 16);
  String get hex => '#${rgb.toRadixString(16).padLeft(6, '0')}';
  @override
  void dispose() {
    input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final valid = _hex.hasMatch(input.text);
    final strings = PuniyuLocalizations.of(context);
    return AlertDialog(
      backgroundColor: c.surfaceRaised,
      scrollable: true,
      title: Text(widget.label),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 44,
            decoration: BoxDecoration(
              color: Color(0xff000000 | rgb),
              borderRadius: Sakura.radius,
              border: Border.all(color: c.borderControl),
            ),
          ),
          for (final (i, label) in [
            'color.red',
            'color.green',
            'color.blue',
          ].indexed)
            Builder(
              builder: (context) {
                final shift = (2 - i) * 8;
                final channel = rgb >> shift & 255;
                return Row(
                  children: [
                    Text(strings.t(label)),
                    Expanded(
                      child: Semantics(
                        label: strings.t(label),
                        child: Slider(
                          activeColor: c.focus,
                          value: channel.toDouble(),
                          max: 255,
                          divisions: 255,
                          semanticFormatterCallback: (v) =>
                              v.round().toString(),
                          onChanged: (v) => setState(() {
                            rgb =
                                (rgb & ~(255 << shift)) | (v.round() << shift);
                            input.text = hex;
                          }),
                        ),
                      ),
                    ),
                    SizedBox(width: 38, child: Text('$channel')),
                  ],
                );
              },
            ),
          TextField(
            controller: input,
            decoration: InputDecoration(
              labelText: strings.t('color.hex'),
              errorText: valid ? null : strings.t('color.invalid'),
            ),
            onChanged: (text) => setState(() {
              if (_hex.hasMatch(text))
                rgb = int.parse(text.substring(1), radix: 16);
            }),
            onSubmitted: (text) {
              if (_hex.hasMatch(text)) Navigator.pop(context, hex);
            },
          ),
        ],
      ),
      actions: [
        PButton(
          variant: PButtonVariant.ghost,
          onPressed: () => Navigator.pop(context),
          child: Text(strings.t('common.cancel')),
        ),
        PButton(
          disabled: !valid,
          onPressed: () => Navigator.pop(context, hex),
          child: Text(strings.t('common.confirm')),
        ),
      ],
    );
  }
}
