import 'package:flutter/widgets.dart';

import '../icons/neo_icon.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_pressable.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_typography.dart';

/// Single mechanical calculator key built strictly on [NeoPressable].
class NeoNumpadKey extends StatelessWidget {
  final String? label;
  final NeoIconKey? icon;
  final Color? color;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;
  final double height;

  const NeoNumpadKey({
    super.key,
    this.label,
    this.icon,
    this.color,
    required this.onTap,
    this.onLongPress,
    this.height = 52.0,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return NeoPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: label ?? icon?.storageKey,
      width: double.infinity,
      height: height,
      color: color ?? neo.surfaceCard,
      elevation: NeoElevation.sm,
      borderRadius: neo.radiusMd,
      child: Center(
        child: icon != null
            ? NeoIcon(
                icon: icon!,
                size: 22,
                color: neo.inkPrimary,
              )
            : Text(
                label ?? '',
                style: NeoTypography.headingMd(color: neo.inkPrimary).copyWith(
                  fontFeatures: NeoTypography.tabularFigures,
                ),
              ),
      ),
    );
  }
}
