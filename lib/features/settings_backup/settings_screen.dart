import 'package:flutter/widgets.dart';

import '../../core/design_system/design_system.dart';

/// Milestone 3 placeholder for Tab 4 (`docs/flows.md` §4; full screen in Milestone 5).
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return Center(
      child: NeoEmptyState(
        icon: NeoIconKey.settings,
        accentColor: neo.financeSavings,
        title: 'Pengaturan & Privasi',
        message: '100% tersimpan di HP-mu. Nggak ada server, nggak ada yang ngintip.',
      ),
    );
  }
}
