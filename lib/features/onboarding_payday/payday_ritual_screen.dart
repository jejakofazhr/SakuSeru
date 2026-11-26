import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/design_system/design_system.dart';
import 'payday_ritual_controller.dart';
import 'payday_step_allocation.dart';
import 'payday_step_envelopes.dart';
import 'payday_step_income.dart';

/// 3-step zero-login Payday Ritual (`docs/flows.md` Flow A).
class PaydayRitualScreen extends ConsumerWidget {
  const PaydayRitualScreen({super.key});

  static const List<String> _stepTitles = <String>[
    'Gajian & Tanggal',
    'Pilih Pos',
    'Bagi Amplop',
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final neo = context.neoTheme;
    final state = ref.watch(paydayRitualControllerProvider);
    final notifier = ref.read(paydayRitualControllerProvider.notifier);

    final body = switch (state.step) {
      0 => const PaydayStepIncome(),
      1 => const PaydayStepEnvelopes(),
      _ => const PaydayStepAllocation(),
    };

    return PopScope(
      canPop: state.step == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          notifier.back();
        }
      },
      child: Scaffold(
        body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
              child: Row(
                children: <Widget>[
                  if (state.step > 0) ...<Widget>[
                    NeoPressable(
                      onTap: notifier.back,
                      semanticLabel: 'Langkah sebelumnya',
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
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Langkah ${state.step + 1} dari 3',
                          style: NeoTypography.captionBold(color: neo.inkSecondary),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          _stepTitles[state.step],
                          style: NeoTypography.headingLg(color: neo.inkPrimary),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (state.errorMessage != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                child: NeoNotice(
                  message: state.errorMessage!,
                  tone: NeoNoticeTone.error,
                ),
              ),
            Expanded(child: body),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
              child: state.step < 2
                  ? NeoButton(
                      label: 'Lanjut',
                      size: NeoButtonSize.lg,
                      fullWidth: true,
                      onPressed: state.canProceed ? notifier.next : null,
                    )
                  : NeoButton(
                      label: 'KUNCI ANGGARAN BULAN INI!',
                      size: NeoButtonSize.lg,
                      fullWidth: true,
                      onPressed: (state.canProceed && !state.isSubmitting)
                          ? () async {
                              final ok = await notifier.submit();
                              if (ok && context.mounted) {
                                context.go('/home');
                              }
                            }
                          : null,
                    ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
