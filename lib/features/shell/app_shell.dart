import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';
import '../transaction_entry/transaction_entry_sheet.dart';
import 'app_toast_host.dart';

/// 4-tab application shell wrapping [StatefulNavigationShell], [AppToastHost], and [NeoBottomNav].
class AppShell extends ConsumerWidget {
  final StatefulNavigationShell navigationShell;

  const AppShell({super.key, required this.navigationShell});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: AppToastHost(child: navigationShell),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: NeoBottomNav(
          currentIndex: navigationShell.currentIndex,
          onSelect: (index) => navigationShell.goBranch(
            index,
            initialLocation: index == navigationShell.currentIndex,
          ),
          onScanTap: () => context.push('/scan'),
          onScanLongPress: () => TransactionEntrySheet.show(context, ref),
        ),
      ),
    );
  }
}
