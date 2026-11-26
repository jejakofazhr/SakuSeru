import 'package:flutter/widgets.dart';

import '../../core/design_system/design_system.dart';

/// Task 3 stub; replaced by the full reactive dashboard in Task 6.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return Center(
      child: NeoEmptyState(
        icon: NeoIconKey.home,
        accentColor: neo.brandPrimary,
        title: 'DashboardScreen',
        message: 'Ringkasan Anggaran Harian',
      ),
    );
  }
}
