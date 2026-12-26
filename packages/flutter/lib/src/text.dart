import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';
import 'package:flutter/services.dart';

import 'button.dart';

enum PTextVariant { body, compact, control, caption, code }

class PText extends StatefulWidget {
  const PText(
    this.text, {
    super.key,
    this.variant = PTextVariant.body,
    this.lines = 0,
    this.copyable = false,
  });
  final String text;
  final PTextVariant variant;
  final int lines;
  final bool copyable;
  @override
  State<PText> createState() => _PTextState();
}

class _PTextState extends State<PText> {
  bool expanded = false;
  String feedback = '';
  @override
  void didUpdateWidget(PText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lines != widget.lines || oldWidget.text != widget.text)
      expanded = false;
    if (oldWidget.text != widget.text || !widget.copyable) feedback = '';
  }

  Future<void> copy() async {
    if (feedback == 'display.copying') return;
    final value = widget.text;
    setState(() => feedback = 'display.copying');
    String result;
    try {
      await Clipboard.setData(ClipboardData(text: value));
      result = 'common.copied';
    } catch (_) {
      result = 'common.copyFailed';
    }
    if (mounted && widget.text == value && widget.copyable)
      setState(() => feedback = result);
  }

  @override
  Widget build(BuildContext context) {
    final variant = widget.variant;
    final style = switch (variant) {
      PTextVariant.body => SakuraTypography.body,
      PTextVariant.compact => SakuraTypography.compact,
      PTextVariant.control => SakuraTypography.label,
      PTextVariant.caption => SakuraTypography.caption,
      PTextVariant.code => SakuraTypography.code,
    };
    final colors = Sakura.of(context);
    final t = PuniyuLocalizations.of(context).t;
    final content = SelectionArea(
      child: Text(
        widget.text,
        style: style
            .of(context)
            .copyWith(
              color: variant == PTextVariant.caption
                  ? colors.foregroundSecondary
                  : colors.foreground,
            ),
        maxLines: widget.lines > 0 && !expanded ? widget.lines : null,
        overflow: widget.lines > 0 && !expanded
            ? TextOverflow.ellipsis
            : TextOverflow.visible,
      ),
    );
    if (widget.lines <= 0 && !widget.copyable) return content;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        content,
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            if (widget.lines > 0)
              Semantics(
                expanded: expanded,
                child: PButton(
                  variant: PButtonVariant.ghost,
                  onPressed: () => setState(() => expanded = !expanded),
                  child: Text(
                    t(expanded ? 'common.collapse' : 'common.expand'),
                  ),
                ),
              ),
            if (widget.copyable)
              PButton(
                variant: PButtonVariant.ghost,
                onPressed: copy,
                child: Text(t('common.copy')),
              ),
            if (widget.copyable)
              Semantics(
                liveRegion: true,
                child: Text(
                  feedback.isEmpty ? '' : t(feedback),
                  style: SakuraTypography.body
                      .of(context)
                      .copyWith(color: colors.foreground),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
