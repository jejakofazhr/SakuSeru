import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';

/// Task 3 stub; replaced by the full 3-step ritual in Task 4.
class PaydayRitualScreen extends StatelessWidget {
  const PaydayRitualScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: NeoEmptyState(
            icon: NeoIconKey.tabungan,
            accentColor: neo.brandPrimary,
            title: 'PaydayRitualScreen',
            message: 'Ritual Gajian Bulanan',
          ),
        ),
      ),
    );
  }
}
