import 'package:flutter/widgets.dart';

import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';

/// Warm Sand loading block used while Drift streams resolve.
class NeoSkeleton extends StatelessWidget {
  final double? width;
  final double height;

  const NeoSkeleton({super.key, this.width, required this.height});

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return NeoSurface(
      width: width,
      height: height,
      color: neo.surfaceMuted,
      elevation: NeoElevation.none,
      borderWidth: neo.borderThin,
      borderRadius: neo.radiusMd,
      child: const SizedBox.shrink(),
    );
  }
}
