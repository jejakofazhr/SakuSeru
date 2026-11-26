import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/providers/clock_provider.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/data/local/app_database.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';
import 'package:sakuseru/features/onboarding_payday/payday_ritual_controller.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  final dict = MerchantDictionary.fromJsonString(
    File('assets/data/id_merchant_dict.json').readAsStringSync(),
  );

  setUp(() {
    db = AppDatabase.inMemory();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        merchantDictionaryProvider.overrideWithValue(dict),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 26, 10)),
      ],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('PaydayRitualController', () {
    test('canProceed requires positive income at step 0 and non-empty envelopes at step 1', () {
      final sub = container.listen(paydayRitualControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(paydayRitualControllerProvider.notifier);

      expect(notifier.canProceed, isFalse);
      notifier.setIncome(5000000);
      expect(notifier.canProceed, isTrue);

      notifier.next();
      expect(container.read(paydayRitualControllerProvider).step, 1);
      expect(notifier.canProceed, isTrue);

      final names = container
          .read(paydayRitualControllerProvider)
          .envelopes
          .map((e) => e.name)
          .toList();
      for (final name in names) {
        notifier.removeEnvelope(name);
      }
      expect(container.read(paydayRitualControllerProvider).envelopes, isEmpty);
      expect(notifier.canProceed, isFalse);
    });

    test('applyTemplate distributes 50/30/20 across Makan, Jajan, Self-Reward, and Tabungan', () {
      final sub = container.listen(paydayRitualControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(paydayRitualControllerProvider.notifier);

      notifier.setIncome(5000000);
      notifier.togglePreset('Bensin');
      notifier.togglePreset('Tagihan');
      notifier.applyTemplate();

      expect(notifier.unallocated, 0);
      final state = container.read(paydayRitualControllerProvider);
      final tabungan = state.envelopes.firstWhere((e) => e.name == 'Tabungan');
      expect(tabungan.allocated, 1000000);
    });

    test('non-round income Rp 4.123.457 splits exactly and setAllocation snaps sub-step headroom',
        () {
      final sub = container.listen(paydayRitualControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(paydayRitualControllerProvider.notifier);

      notifier.setIncome(4123457);
      notifier.togglePreset('Bensin');
      notifier.togglePreset('Tagihan');
      notifier.togglePreset('Self-Reward');
      notifier.applyTemplate();

      expect(notifier.unallocated, 0);

      notifier.setAllocation(0, 0);
      final headroom =
          container.read(paydayRitualControllerProvider).envelopes[0].allocated +
              notifier.unallocated;
      expect(headroom, greaterThan(10000));

      notifier.setAllocation(0, headroom - 4000);
      expect(notifier.unallocated, 0);
    });

    test('setAllocation clamps at available headroom and never lets unallocated go negative', () {
      final sub = container.listen(paydayRitualControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(paydayRitualControllerProvider.notifier);

      notifier.setIncome(1000000);
      notifier.setAllocation(0, 600000);
      notifier.setAllocation(1, 99999999);

      final state = container.read(paydayRitualControllerProvider);
      expect(state.envelopes[1].allocated, 400000);
      expect(notifier.unallocated, 0);
    });

    test('addCustomEnvelope rejects blank and normalized-duplicate names', () {
      final sub = container.listen(paydayRitualControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(paydayRitualControllerProvider.notifier);

      notifier.addCustomEnvelope(
        name: '   ',
        iconKey: 'ic_jajan',
        colorToken: 'financeSnack',
      );
      expect(container.read(paydayRitualControllerProvider).errorMessage, isNotNull);

      notifier.addCustomEnvelope(
        name: ' makan ',
        iconKey: 'ic_makan',
        colorToken: 'financeFood',
      );
      expect(container.read(paydayRitualControllerProvider).errorMessage, isNotNull);

      notifier.addCustomEnvelope(
        name: 'Kucing',
        iconKey: 'ic_self_reward',
        colorToken: 'financeReward',
      );
      expect(container.read(paydayRitualControllerProvider).errorMessage, isNull);
      expect(
        container.read(paydayRitualControllerProvider).envelopes.any((e) => e.name == 'Kucing'),
        isTrue,
      );
    });

    test('submit creates active period and updates settings, then rejects duplicate active period',
        () async {
      final sub = container.listen(paydayRitualControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(paydayRitualControllerProvider.notifier);

      notifier.setDisplayName('Budi');
      notifier.setPaydayDay(25);
      notifier.setIncome(5000000);
      notifier.next();
      notifier.next();
      notifier.applyTemplate();

      final ok = await notifier.submit();
      expect(ok, isTrue);

      final period = await container.read(periodRepositoryProvider).getActivePeriod();
      expect(period, isNotNull);
      expect(period!.label, 'Desember 2026');
      expect(period.startDate, '2026-11-25');

      final settings = await container.read(settingsRepositoryProvider).getSettings();
      expect(settings.displayName, 'Budi');
      expect(settings.defaultPaydayDay, 25);

      final secondOk = await notifier.submit();
      expect(secondOk, isFalse);
      expect(
        container.read(paydayRitualControllerProvider).errorMessage,
        contains('periode'),
      );
    });
  });
}
