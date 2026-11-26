import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/design_system.dart';
import '../../core/errors/app_exception.dart';
import '../../core/providers/domain_providers.dart';
import '../../domain/entities/envelope_entity.dart';
import '../transaction_entry/transaction_entry_sheet.dart';

/// Instant (`<20ms`) quick-entry bar routing natural strings into [TransactionEntrySheet].
class QuickTextBar extends ConsumerStatefulWidget {
  const QuickTextBar({super.key});

  @override
  ConsumerState<QuickTextBar> createState() => _QuickTextBarState();
}

class _QuickTextBarState extends ConsumerState<QuickTextBar> {
  final TextEditingController _controller = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit(String raw) async {
    final envelopes =
        ref.read(activeEnvelopesStreamProvider).value ?? const <EnvelopeSummary>[];
    try {
      final draft =
          await ref.read(quickTextAdapterProvider).parse(raw, envelopes);
      if (!mounted) return;
      _controller.clear();
      setState(() => _errorText = null);
      await TransactionEntrySheet.show(context, ref, draft: draft);
    } on DomainValidationException catch (e) {
      if (!mounted) return;
      setState(() => _errorText = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    return NeoInputShell(
      controller: _controller,
      hintText: 'Ketik cepat: "bensin 30k"',
      errorText: _errorText,
      textInputAction: TextInputAction.done,
      leading: NeoIconBadge(
        icon: NeoIconKey.bolt,
        backgroundColor: neo.brandPrimary,
        size: 32,
        elevation: NeoElevation.none,
      ),
      onChanged: (_) {
        if (_errorText != null) {
          setState(() => _errorText = null);
        }
      },
      onSubmitted: _handleSubmit,
    );
  }
}
