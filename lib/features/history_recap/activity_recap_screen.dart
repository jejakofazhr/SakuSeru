import 'package:flutter/widgets.dart';

import '../../core/design_system/design_system.dart';

/// Milestone 3 placeholder for Tab 2 (`docs/flows.md` §3; full screen in Milestone 5).
class ActivityRecapScreen extends StatelessWidget {
  const ActivityRecapScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return Center(
      child: NeoEmptyState(
        icon: NeoIconKey.rekap,
        accentColor: neo.brandPrimary,
        title: 'Riwayat Transaksi',
        message: 'Dompet masih aman terkendali. Yuk catat transaksi pertamamu!',
      ),
    );
  }
}
