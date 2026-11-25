import 'package:flutter/widgets.dart';

import '../icons/neo_icon.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_pressable.dart';
import '../theme/neo_theme_extension.dart';

/// 56x56 Sun Yellow floating scan button (`docs/design.md` §5):
/// - Tap: opens receipt camera scanner
/// - Long-press: opens quick manual entry sheet
class NeoScanFab extends StatelessWidget {
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const NeoScanFab({
    super.key,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return NeoPressable(
      onTap: onTap,
      onLongPress: onLongPress,
      semanticLabel: 'Scan Struk atau Catat Cepat',
      width: 56.0,
      height: 56.0,
      color: neo.brandPrimary,
      borderWidth: neo.borderHeavy,
      borderRadius: neo.radiusLg,
      elevation: NeoElevation.lg,
      child: Center(
        child: NeoIcon(
          icon: NeoIconKey.scanReceipt,
          size: 26.0,
          strokeWidth: 2.2,
          color: neo.inkPrimary,
        ),
      ),
    );
  }
}
