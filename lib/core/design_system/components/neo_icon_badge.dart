import 'package:flutter/widgets.dart';

import '../icons/neo_icon.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';

/// Bordered square category icon badge with hard-offset `NeoElevation.sm`.
class NeoIconBadge extends StatelessWidget {
  final NeoIconKey icon;
  final Color backgroundColor;
  final double size;
  final NeoElevation elevation;

  const NeoIconBadge({
    super.key,
    required this.icon,
    required this.backgroundColor,
    this.size = 36.0,
    this.elevation = NeoElevation.sm,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return NeoSurface(
      width: size,
      height: size,
      color: backgroundColor,
      borderWidth: neo.borderThin,
      borderRadius: neo.radiusSm,
      elevation: elevation,
      child: Center(
        child: NeoIcon(
          icon: icon,
          size: size * 0.54,
          color: neo.inkPrimary,
        ),
      ),
    );
  }
}
