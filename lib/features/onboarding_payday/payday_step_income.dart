import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/design_system/design_system.dart';
import 'payday_ritual_controller.dart';

class PaydayStepIncome extends ConsumerStatefulWidget {
  const PaydayStepIncome({super.key});

  @override
  ConsumerState<PaydayStepIncome> createState() => _PaydayStepIncomeState();
}

class _PaydayStepIncomeState extends ConsumerState<PaydayStepIncome> {
  late final TextEditingController _nameController;
  late final NeoNumpadController _numpadController;

  static const List<int> _quickPaydays = <int>[1, 5, 15, 25, 28, 31];

  @override
  void initState() {
    super.initState();
    final initial = ref.read(paydayRitualControllerProvider);
    _nameController = TextEditingController(text: initial.displayName);
    _numpadController = NeoNumpadController(initial.income);
    _numpadController.addListener(_handleNumpadChanged);
  }

  void _handleNumpadChanged() {
    ref
        .read(paydayRitualControllerProvider.notifier)
        .setIncome(_numpadController.value);
  }

  @override
  void dispose() {
    _numpadController.removeListener(_handleNumpadChanged);
    _numpadController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final neo = context.neoTheme;
    final state = ref.watch(paydayRitualControllerProvider);
    final notifier = ref.read(paydayRitualControllerProvider.notifier);

    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          NeoInputShell(
            controller: _nameController,
            labelText: 'Nama Panggilan (opsional)',
            hintText: 'Contoh: Budi',
            onChanged: notifier.setDisplayName,
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              Text(
                'Tanggal Gajian: ${state.paydayDay}',
                style: NeoTypography.labelSm(color: neo.inkPrimary),
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  NeoPressable(
                    onTap: state.paydayDay > 1
                        ? () => notifier.setPaydayDay(state.paydayDay - 1)
                        : null,
                    semanticLabel: 'Kurangi tanggal gajian',
                    width: 48,
                    height: 48,
                    color: neo.surfaceCard,
                    elevation: NeoElevation.sm,
                    borderRadius: neo.radiusSm,
                    child: Center(
                      child: Text(
                        '-',
                        style: NeoTypography.titleSm(color: neo.inkPrimary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  NeoPressable(
                    onTap: state.paydayDay < 31
                        ? () => notifier.setPaydayDay(state.paydayDay + 1)
                        : null,
                    semanticLabel: 'Tambah tanggal gajian',
                    width: 48,
                    height: 48,
                    color: neo.surfaceCard,
                    elevation: NeoElevation.sm,
                    borderRadius: neo.radiusSm,
                    child: Center(
                      child: Text(
                        '+',
                        style: NeoTypography.titleSm(color: neo.inkPrimary),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: <Widget>[
                for (int i = 0; i < _quickPaydays.length; i++) ...<Widget>[
                  if (i > 0) const SizedBox(width: 8),
                  NeoPillChip(
                    label: 'Tgl ${_quickPaydays[i]}',
                    selected: state.paydayDay == _quickPaydays[i],
                    onTap: () => notifier.setPaydayDay(_quickPaydays[i]),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 12),
          NeoSurface(
            width: double.infinity,
            color: neo.brandPrimary,
            elevation: NeoElevation.md,
            borderRadius: neo.radiusMd,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  'PEMASUKAN BULAN INI',
                  style: NeoTypography.captionBold(color: neo.inkPrimary),
                ),
                const SizedBox(height: 4),
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: NeoCurrencyText(
                    amount: state.income,
                    scale: NeoCurrencyScale.hero,
                    color: neo.inkPrimary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          NeoNumpad(controller: _numpadController),
        ],
      ),
    );
  }
}
