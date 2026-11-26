import 'package:flutter/widgets.dart';

import '../../core/design_system/design_system.dart';

/// Milestone 3 placeholder for Tab 3 (`docs/flows.md` §3; full screen in Milestone 5).
class SelfRewardScreen extends StatelessWidget {
  const SelfRewardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return Center(
      child: NeoEmptyState(
        icon: NeoIconKey.selfReward,
        accentColor: neo.financeReward,
        title: 'Celengan Self-Reward',
        message: 'Kerja keras butuh apresiasi! Mau nabung buat apa?',
      ),
    );
  }
}
