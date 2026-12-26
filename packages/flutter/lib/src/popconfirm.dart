import 'package:material_ui/material_ui.dart';
import 'package:puniyu_i18n/puniyu_i18n.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'button.dart';
import 'overlay/popup.dart';

class PPopconfirm extends StatelessWidget {
  const PPopconfirm({
    super.key,
    required this.child,
    required this.title,
    this.onConfirm,
    this.onCancel,
    this.disabled = false,
    this.variant = PButtonVariant.primary,
    this.size = PSize.md,
  });
  final Widget child;
  final bool disabled;
  final PButtonVariant variant;
  final PSize size;
  final String title;
  final VoidCallback? onConfirm, onCancel;
  @override
  Widget build(BuildContext context) => Popup(
    trigger: child,
    disabled: disabled,
    variant: variant,
    size: size,
    builder: (close) => Semantics(
      container: true,
      explicitChildNodes: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        spacing: SakuraSpacing.lg,
        children: [
          Semantics(
            header: true,
            child: Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Wrap(
            alignment: WrapAlignment.end,
            spacing: SakuraSpacing.sm,
            runSpacing: SakuraSpacing.sm,
            children: [
              PButton(
                size: PSize.sm,
                variant: PButtonVariant.secondary,
                onPressed: () {
                  close();
                  onCancel?.call();
                },
                child: Text(PuniyuLocalizations.of(context).t('common.cancel')),
              ),
              PButton(
                size: PSize.sm,
                onPressed: () {
                  close();
                  onConfirm?.call();
                },
                child: Text(
                  PuniyuLocalizations.of(context).t('common.confirm'),
                ),
              ),
            ],
          ),
        ],
      ),
    ),
  );
}
