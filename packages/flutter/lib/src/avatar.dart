import 'package:material_ui/material_ui.dart';
import 'package:puniyu_styles/puniyu_styles.dart';

import 'image.dart';

class PAvatar extends StatelessWidget {
  const PAvatar({
    super.key,
    this.src,
    this.alt = '',
    this.size = PSize.md,
    this.text,
    this.child,
  }) : assert(size is PSize || size is num && size >= 0);
  final String? src, text;
  final String alt;
  final Object size;
  final Widget? child;
  @override
  Widget build(BuildContext context) {
    final c = Sakura.of(context);
    final source = PImage.provider(src ?? '');
    final fallback = Center(
      child: DefaultTextStyle(
        style: Sakura.textStyle(
          context,
          size: SakuraTypography.body.size,
          height: 1,
        ).copyWith(color: c.accentForeground, fontWeight: FontWeight.w600),
        maxLines: 1,
        softWrap: false,
        child: child ?? Text(text ?? (alt.isEmpty ? '' : alt.characters.first)),
      ),
    );
    return Semantics(
      image: alt.isNotEmpty,
      label: alt.isEmpty ? null : alt,
      excludeSemantics: alt.isNotEmpty,
      child: ClipOval(
        child: SizedBox.square(
          dimension: size is PSize
              ? (size as PSize).height
              : (size as num).toDouble(),
          child: ColoredBox(
            color: c.accentBackground,
            child: source == null
                ? fallback
                : Image(
                    image: source,
                    fit: BoxFit.cover,
                    excludeFromSemantics: true,
                    errorBuilder: (_, _, _) => fallback,
                  ),
          ),
        ),
      ),
    );
  }
}
