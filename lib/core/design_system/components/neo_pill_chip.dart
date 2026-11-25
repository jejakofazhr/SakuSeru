import 'package:flutter/widgets.dart';

import '../icons/neo_icon.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_pressable.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_typography.dart';

/// 1-tap category selector & period filter pill chip (`docs/design.md` §5).
class NeoPillChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final Color? selectedColor;
  final NeoIconKey? leadingIcon;
  final bool showAiSparkle;

  const NeoPillChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.selectedColor,
    this.leadingIcon,
    this.showAiSparkle = false,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final fillColor = selected
        ? (selectedColor ?? neo.brandPrimary)
        : neo.surfaceCard;

    return NeoPressable(
      onTap: onTap,
      semanticLabel: label,
      color: fillColor,
      elevation: selected ? NeoElevation.sm : NeoElevation.none,
      borderWidth: neo.borderThin,
      borderRadius: neo.radiusPill,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (leadingIcon != null) ...<Widget>[
            NeoIcon(icon: leadingIcon!, size: 15, color: neo.inkPrimary),
            const SizedBox(width: 6),
          ],
          Text(
            label,
            style: NeoTypography.labelSm(color: neo.inkPrimary),
          ),
          if (showAiSparkle) ...<Widget>[
            const SizedBox(width: 5),
            NeoIcon(
              icon: NeoIconKey.aiSparkle,
              size: 14,
              color: neo.inkPrimary,
            ),
          ],
        ],
      ),
    );
  }
}
