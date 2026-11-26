import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/design_system/icons/neo_icon_key.dart';
import 'package:sakuseru/core/utils/merchant_normalizer.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/envelope_preset.dart';
import 'package:sakuseru/domain/services/budget_calculator.dart';

void main() {
  group('EnvelopePresets', () {
    test('exposes the six default pos in spec order with exact attributes', () {
      const presets = EnvelopePresets.defaults;
      expect(
        presets.map((p) => p.name).toList(),
        <String>['Makan', 'Jajan', 'Bensin', 'Tagihan', 'Self-Reward', 'Tabungan'],
      );

      final byName = {for (final p in presets) p.name: p};
      expect(byName['Makan']!.type, EnvelopeType.expense);
      expect(byName['Makan']!.colorToken, 'financeFood');
      expect(byName['Makan']!.bucket, AllocationBucket.needs);
      expect(byName['Jajan']!.bucket, AllocationBucket.wants);
      expect(byName['Bensin']!.colorToken, 'financeTransport');
      expect(byName['Tagihan']!.type, EnvelopeType.fixedBill);
      expect(byName['Tagihan']!.colorToken, 'brandPrimary');
      expect(byName['Self-Reward']!.type, EnvelopeType.selfReward);
      expect(byName['Tabungan']!.type, EnvelopeType.savings);
      expect(byName['Tabungan']!.bucket, AllocationBucket.savings);
    });

    test('Tagihan and Tabungan are excluded from Safe-to-Spend, names stay unique after normalizing',
        () {
      const presets = EnvelopePresets.defaults;
      for (final p in presets) {
        final expected = p.name != 'Tagihan' && p.name != 'Tabungan';
        expect(p.includeInSafeToSpend, expected, reason: p.name);
      }

      final normalized = presets.map((p) => MerchantNormalizer.normalize(p.name)).toSet();
      expect(normalized.length, presets.length);
    });

    test('every iconKey resolves to a real NeoIconKey', () {
      for (final p in EnvelopePresets.defaults) {
        expect(NeoIconKey.fromStorageKey(p.iconKey).storageKey, p.iconKey, reason: p.name);
      }
    });
  });
}
