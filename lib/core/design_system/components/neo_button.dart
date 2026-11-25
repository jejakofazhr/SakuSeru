import 'package:flutter/widgets.dart';

import '../icons/neo_icon.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_pressable.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_typography.dart';

enum NeoButtonVariant { primary, secondary, reward, danger }

enum NeoButtonSize { sm, md, lg }

/// Tactile NeoBut button strictly composed on [NeoPressable] (`docs/design.md` §5).
class NeoButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final NeoButtonVariant variant;
  final NeoButtonSize size;
  final NeoIconKey? leadingIcon;
  final bool fullWidth;

  const NeoButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = NeoButtonVariant.primary,
    this.size = NeoButtonSize.md,
    this.leadingIcon,
    this.fullWidth = false,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;

    final backgroundColor = switch (variant) {
      NeoButtonVariant.primary => neo.brandPrimary,
      NeoButtonVariant.secondary => neo.surfaceCard,
      NeoButtonVariant.reward => neo.financeReward,
      NeoButtonVariant.danger => neo.financeOverbudget,
    };

    final (double visualHeight, double horizontalPadding, double iconSize, NeoElevation elevation) =
        switch (size) {
      NeoButtonSize.sm => (40.0, 14.0, 16.0, NeoElevation.sm),
      NeoButtonSize.md => (48.0, 18.0, 18.0, NeoElevation.md),
      NeoButtonSize.lg => (54.0, 22.0, 20.0, NeoElevation.md),
    };

    final textStyle = switch (size) {
      NeoButtonSize.sm => NeoTypography.labelSm(color: neo.inkPrimary),
      NeoButtonSize.md => NeoTypography.titleSm(color: neo.inkPrimary),
      NeoButtonSize.lg => NeoTypography.titleSm(color: neo.inkPrimary).copyWith(
          fontSize: 16,
          fontWeight: FontWeight.w700,
        ),
    };

    return NeoPressable(
      onTap: onPressed,
      semanticLabel: label,
      color: backgroundColor,
      elevation: elevation,
      borderRadius: neo.radiusMd,
      width: fullWidth ? double.infinity : null,
      height: visualHeight,
      padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
      child: Row(
        mainAxisSize: fullWidth ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (leadingIcon != null) ...<Widget>[
            NeoIcon(
              icon: leadingIcon!,
              size: iconSize,
              color: neo.inkPrimary,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textStyle,
            ),
          ),
        ],
      ),
    );
  }
}
