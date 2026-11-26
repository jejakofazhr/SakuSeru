import 'package:flutter/widgets.dart';

import '../icons/neo_icon.dart';
import '../icons/neo_icon_key.dart';
import '../primitives/neo_pressable.dart';
import '../primitives/neo_surface.dart';
import '../theme/neo_theme_extension.dart';
import '../tokens/neo_colors.dart';
import '../tokens/neo_typography.dart';
import 'neo_scan_fab.dart';

/// Bottom navigation with 4 tabs and the center [NeoScanFab] (`docs/flows.md` §1).
class NeoBottomNav extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onSelect;
  final VoidCallback onScanTap;
  final VoidCallback onScanLongPress;

  const NeoBottomNav({
    super.key,
    required this.currentIndex,
    required this.onSelect,
    required this.onScanTap,
    required this.onScanLongPress,
  });

  static const double _tabHeight = 52;

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;

    return NeoSurface(
      width: double.infinity,
      color: neo.surfaceCard,
      elevation: NeoElevation.none,
      borderRadius: 0,
      customBorder: Border(
        top: BorderSide(color: neo.inkPrimary, width: neo.borderStandard),
      ),
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 14),
      child: Row(
        children: <Widget>[
          Expanded(child: _tab(context, 0, 'Home', NeoIconKey.home)),
          Expanded(child: _tab(context, 1, 'Riwayat', NeoIconKey.rekap)),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: NeoScanFab(onTap: onScanTap, onLongPress: onScanLongPress),
          ),
          Expanded(child: _tab(context, 2, 'Reward', NeoIconKey.selfReward)),
          Expanded(child: _tab(context, 3, 'Atur', NeoIconKey.settings)),
        ],
      ),
    );
  }

  Widget _tab(BuildContext context, int index, String label, NeoIconKey icon) {
    final neo = context.neoTheme;
    final isActive = index == currentIndex;

    return NeoPressable(
      onTap: () => onSelect(index),
      semanticLabel: label,
      width: double.infinity,
      height: _tabHeight,
      color: isActive ? neo.brandPrimary : neo.surfaceCard,
      borderColor: isActive ? neo.inkPrimary : NeoColors.transparent,
      borderWidth: neo.borderThin,
      elevation: NeoElevation.none,
      borderRadius: neo.radiusMd,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          NeoIcon(icon: icon, size: 20, color: neo.inkPrimary),
          const SizedBox(height: 2),
          Text(label, style: NeoTypography.captionBold(color: neo.inkPrimary)),
        ],
      ),
    );
  }
}
