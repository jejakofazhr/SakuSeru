import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/design_system.dart';
import '../../core/utils/merchant_normalizer.dart';
import '../../domain/entities/envelope_preset.dart';
import 'payday_ritual_controller.dart';

class PaydayStepEnvelopes extends ConsumerStatefulWidget {
  const PaydayStepEnvelopes({super.key});

  @override
  ConsumerState<PaydayStepEnvelopes> createState() =>
      _PaydayStepEnvelopesState();
}

class _PaydayStepEnvelopesState extends ConsumerState<PaydayStepEnvelopes> {
  final TextEditingController _customNameController = TextEditingController();
  String _selectedIconKey = 'ic_jajan';
  String _selectedColorToken = 'financeSnack';

  static const List<(String, String)> _customStyles = <(String, String)>[
    ('ic_jajan', 'financeSnack'),
    ('ic_makan', 'financeFood'),
    ('ic_bensin', 'financeTransport'),
    ('ic_self_reward', 'financeReward'),
    ('ic_tabungan', 'financeSavings'),
  ];

  @override
  void dispose() {
    _customNameController.dispose();
    super.dispose();
  }

  void _handleAddCustom() {
    final notifier = ref.read(paydayRitualControllerProvider.notifier);
    final beforeCount = ref.read(paydayRitualControllerProvider).envelopes.length;
    notifier.addCustomEnvelope(
      name: _customNameController.text,
      iconKey: _selectedIconKey,
      colorToken: _selectedColorToken,
    );
    final afterCount = ref.read(paydayRitualControllerProvider).envelopes.length;
    if (afterCount > beforeCount) {
      _customNameController.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final state = ref.watch(paydayRitualControllerProvider);
    final notifier = ref.read(paydayRitualControllerProvider.notifier);

    final selectedNorms = state.envelopes
        .map((e) => MerchantNormalizer.normalize(e.name))
        .toSet();

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          Text(
            'Preset Amplop 1-Tap',
            style: NeoTypography.titleSm(color: neo.inkPrimary),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              for (final preset in EnvelopePresets.defaults)
                NeoPillChip(
                  label: preset.name,
                  leadingIcon: NeoIconKey.fromStorageKey(preset.iconKey),
                  selectedColor: neo.accentForToken(preset.colorToken),
                  selected: selectedNorms.contains(
                    MerchantNormalizer.normalize(preset.name),
                  ),
                  onTap: () => notifier.togglePreset(preset.name),
                ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Tambah Pos Kustom',
            style: NeoTypography.titleSm(color: neo.inkPrimary),
          ),
          const SizedBox(height: 10),
          NeoInputShell(
            controller: _customNameController,
            hintText: 'Contoh: Kucing atau Kosan',
            onSubmitted: (_) => _handleAddCustom(),
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              Expanded(
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: <Widget>[
                      for (final style in _customStyles) ...<Widget>[
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: NeoPressable(
                            onTap: () => setState(() {
                              _selectedIconKey = style.$1;
                              _selectedColorToken = style.$2;
                            }),
                            semanticLabel: 'Pilih ikon ${style.$1}',
                            width: 48,
                            height: 48,
                            color: neo.accentForToken(style.$2),
                            elevation: _selectedIconKey == style.$1
                                ? NeoElevation.md
                                : NeoElevation.none,
                            borderRadius: neo.radiusSm,
                            child: Center(
                              child: NeoIcon(
                                icon: NeoIconKey.fromStorageKey(style.$1),
                                size: 20,
                                color: neo.inkPrimary,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 8),
              NeoButton(
                label: 'Tambah',
                size: NeoButtonSize.sm,
                variant: NeoButtonVariant.secondary,
                onPressed: _handleAddCustom,
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text(
            'Pos Aktif (${state.envelopes.length})',
            style: NeoTypography.titleSm(color: neo.inkPrimary),
          ),
          const SizedBox(height: 10),
          for (final env in state.envelopes) ...<Widget>[
            NeoSurface(
              width: double.infinity,
              color: neo.surfaceCard,
              elevation: NeoElevation.sm,
              borderRadius: neo.radiusMd,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: <Widget>[
                  NeoIconBadge(
                    icon: NeoIconKey.fromStorageKey(env.iconKey),
                    backgroundColor: neo.accentForToken(env.colorToken),
                    size: 36,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      env.name,
                      style: NeoTypography.titleSm(color: neo.inkPrimary),
                    ),
                  ),
                  NeoPressable(
                    onTap: () => notifier.removeEnvelope(env.name),
                    semanticLabel: 'Hapus pos ${env.name}',
                    width: 48,
                    height: 48,
                    color: neo.surfaceMuted,
                    elevation: NeoElevation.none,
                    borderRadius: neo.radiusSm,
                    child: Center(
                      child: NeoIcon(
                        icon: NeoIconKey.close,
                        size: 16,
                        color: neo.inkPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
          ],
        ],
      ),
    );
  }
}
