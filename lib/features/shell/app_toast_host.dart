import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/design_system.dart';
import '../../core/errors/app_exception.dart';
import '../../core/providers/app_toast_provider.dart';
import '../../core/providers/domain_providers.dart';

/// Overlays the 4-second [NeoToast] above the bottom navigation bar (`docs/flows.md` Flow B).
class AppToastHost extends ConsumerWidget {
  final Widget child;

  const AppToastHost({super.key, required this.child});

  Future<void> _handleUndo(WidgetRef ref, String transactionId) async {
    try {
      await ref
          .read(recordTransactionUseCaseProvider)
          .undoTransaction(transactionId);
      ref.read(appToastProvider.notifier).dismiss();
    } on DomainValidationException catch (e) {
      ref.read(appToastProvider.notifier).showInfo(e.message);
    } catch (_) {
      ref.read(appToastProvider.notifier).showInfo('Gagal membatalkan transaksi.');
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toast = ref.watch(appToastProvider);

    return Stack(
      children: <Widget>[
        Positioned.fill(child: child),
        if (toast != null)
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: NeoToast(
              key: ValueKey<int>(toast.id),
              message: toast.message,
              onUndo: toast.undoTransactionId != null
                  ? () => _handleUndo(ref, toast.undoTransactionId!)
                  : null,
              onDismissed: () => ref.read(appToastProvider.notifier).dismiss(),
            ),
          ),
      ],
    );
  }
}
