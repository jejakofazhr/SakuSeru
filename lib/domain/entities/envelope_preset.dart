import '../services/budget_calculator.dart';
import 'envelope_entity.dart';

class EnvelopePreset {
  final String name;
  final EnvelopeType type;
  final String iconKey;
  final String colorToken;
  final bool includeInSafeToSpend;
  final AllocationBucket bucket;

  const EnvelopePreset({
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorToken,
    required this.includeInSafeToSpend,
    required this.bucket,
  });
}

/// One-tap default pos offered on the payday ritual (`docs/flows.md` Flow A step 2).
abstract final class EnvelopePresets {
  static const List<EnvelopePreset> defaults = <EnvelopePreset>[
    EnvelopePreset(
      name: 'Makan',
      type: EnvelopeType.expense,
      iconKey: 'ic_makan',
      colorToken: 'financeFood',
      includeInSafeToSpend: true,
      bucket: AllocationBucket.needs,
    ),
    EnvelopePreset(
      name: 'Jajan',
      type: EnvelopeType.expense,
      iconKey: 'ic_jajan',
      colorToken: 'financeSnack',
      includeInSafeToSpend: true,
      bucket: AllocationBucket.wants,
    ),
    EnvelopePreset(
      name: 'Bensin',
      type: EnvelopeType.expense,
      iconKey: 'ic_bensin',
      colorToken: 'financeTransport',
      includeInSafeToSpend: true,
      bucket: AllocationBucket.needs,
    ),
    EnvelopePreset(
      name: 'Tagihan',
      type: EnvelopeType.fixedBill,
      iconKey: 'ic_tagihan',
      colorToken: 'brandPrimary',
      includeInSafeToSpend: false,
      bucket: AllocationBucket.needs,
    ),
    EnvelopePreset(
      name: 'Self-Reward',
      type: EnvelopeType.selfReward,
      iconKey: 'ic_self_reward',
      colorToken: 'financeReward',
      includeInSafeToSpend: true,
      bucket: AllocationBucket.wants,
    ),
    EnvelopePreset(
      name: 'Tabungan',
      type: EnvelopeType.savings,
      iconKey: 'ic_tabungan',
      colorToken: 'financeSavings',
      includeInSafeToSpend: false,
      bucket: AllocationBucket.savings,
    ),
  ];
}
