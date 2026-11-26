import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/design_system.dart';
import '../../core/errors/app_exception.dart';
import '../../core/providers/app_toast_provider.dart';
import '../../core/providers/domain_providers.dart';

/// Overlays the 4-second [NeoToast] on the active route (`docs/flows.md` Flow B).
class AppToastHost extends ConsumerStatefulWidget {
  final Widget child;

  const AppToastHost({super.key, required this.child});

  @override
  ConsumerState<AppToastHost> createState() => _AppToastHostState();
}

class _AppToastHostState extends ConsumerState<AppToastHost> {
  final Set<String> _inFlightUndos = <String>{};

  Future<void> _handleUndo(String transactionId) async {
    if (!_inFlightUndos.add(transactionId)) return;
    try {
      await ref
          .read(recordTransactionUseCaseProvider)
          .undoTransaction(transactionId);
      if (!mounted) return;
      ref.read(appToastProvider.notifier).dismiss();
    } on DomainValidationException catch (e) {
      if (!mounted) return;
      ref.read(appToastProvider.notifier).showInfo(e.message);
    } catch (_) {
      if (!mounted) return;
      ref
          .read(appToastProvider.notifier)
          .showInfo('Gagal membatalkan transaksi.');
    } finally {
      _inFlightUndos.remove(transactionId);
    }
  }

  @override
  Widget build(BuildContext context) {
    final toast = ref.watch(appToastProvider);
    final isCurrentRoute = ModalRoute.of(context)?.isCurrent ?? true;

    return Stack(
      children: <Widget>[
        Positioned.fill(child: widget.child),
        if (toast != null && isCurrentRoute)
          Positioned(
            left: 16,
            right: 16,
            bottom: 12,
            child: NeoToast(
              key: ValueKey<int>(toast.id),
              message: toast.message,
              onUndo: toast.undoTransactionId != null
                  ? () => _handleUndo(toast.undoTransactionId!)
                  : null,
              onDismissed: () => ref.read(appToastProvider.notifier).dismiss(),
            ),
          ),
      ],
    );
  }
}
