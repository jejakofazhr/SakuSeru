import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/design_system.dart';
import 'payday_ritual_controller.dart';

class PaydayStepAllocation extends ConsumerWidget {
  const PaydayStepAllocation({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neoTheme;
    final state = ref.watch(paydayRitualControllerProvider);
    final notifier = ref.read(paydayRitualControllerProvider.notifier);
    final unallocated = state.unallocated;

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          NeoSurface(
            width: double.infinity,
            color: neo.surfaceCard,
            elevation: NeoElevation.md,
            borderRadius: neo.radiusMd,
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'Sisa Belum Dibagi',
                  style: NeoTypography.labelSm(color: neo.inkSecondary),
                ),
                const SizedBox(height: 4),
                NeoCurrencyText(
                  amount: unallocated,
                  scale: NeoCurrencyScale.card,
                  color: unallocated == 0 ? neo.financeSafe : neo.inkPrimary,
                ),
                const SizedBox(height: 12),
                NeoButton(
                  label: 'Pakai Template 50-30-20',
                  variant: NeoButtonVariant.secondary,
                  size: NeoButtonSize.sm,
                  fullWidth: true,
                  leadingIcon: NeoIconKey.aiSparkle,
                  onPressed: notifier.applyTemplate,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          for (int i = 0; i < state.envelopes.length; i++) ...<Widget>[
            _EnvelopeSliderRow(
              index: i,
              envelope: state.envelopes[i],
              unallocated: unallocated,
              onChanged: (amount) => notifier.setAllocation(i, amount),
            ),
            const SizedBox(height: 10),
          ],
        ],
      ),
    );
  }
}

class _EnvelopeSliderRow extends StatelessWidget {
  final int index;
  final RitualEnvelope envelope;
  final int unallocated;
  final ValueChanged<int> onChanged;

  const _EnvelopeSliderRow({
    required this.index,
    required this.envelope,
    required this.unallocated,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final accent = neo.accentForToken(envelope.colorToken);

    return NeoSurface(
      width: double.infinity,
      color: neo.surfaceCard,
      elevation: NeoElevation.sm,
      borderRadius: neo.radiusMd,
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Row(
            children: <Widget>[
              NeoIconBadge(
                icon: NeoIconKey.fromStorageKey(envelope.iconKey),
                backgroundColor: accent,
                size: 32,
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  envelope.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: NeoTypography.titleSm(color: neo.inkPrimary),
                ),
              ),
              NeoCurrencyText(
                amount: envelope.allocated,
                scale: NeoCurrencyScale.row,
                color: neo.inkPrimary,
              ),
            ],
          ),
          NeoAllocationSlider(
            value: envelope.allocated,
            max: envelope.allocated + unallocated,
            accentColor: accent,
            semanticLabel: envelope.name,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}
