import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';
import '../shell/app_toast_host.dart';
import 'transaction_entry_sheet.dart';

/// Milestone 3 `/scan` placeholder (ML Kit OCR camera pipeline arrives in Milestone 4).
class ReceiptCameraScreen extends ConsumerWidget {
  const ReceiptCameraScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neoTheme;
    return Scaffold(
      body: SafeArea(
        child: AppToastHost(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                child: NeoPressable(
                  onTap: () {
                    if (context.canPop()) {
                      context.pop();
                    } else {
                      context.go('/home');
                    }
                  },
                  semanticLabel: 'Kembali',
                  width: 48,
                  height: 48,
                  color: neo.surfaceCard,
                  elevation: NeoElevation.sm,
                  borderRadius: neo.radiusMd,
                  child: Center(
                    child: NeoIcon(
                      icon: NeoIconKey.back,
                      size: 20,
                      color: neo.inkPrimary,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: Center(
                  child: NeoEmptyState(
                    icon: NeoIconKey.scanReceipt,
                    accentColor: neo.brandPrimary,
                    title: 'Scan Struk Offline',
                    message:
                        'Scan struk hadir di pembaruan berikutnya. Sementara itu, catat manual dulu ya.',
                    actionLabel: 'Catat Manual',
                    onAction: () async {
                      final saved =
                          await TransactionEntrySheet.show(context, ref);
                      if (saved && context.mounted && context.canPop()) {
                        context.pop();
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
