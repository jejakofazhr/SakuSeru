import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/providers/clock_provider.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/core/providers/presentation_providers.dart';
import 'package:sakuseru/domain/entities/app_settings_entity.dart';
import 'package:sakuseru/domain/entities/budget_period_entity.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/services/dashboard_snapshot_builder.dart';

void main() {
  final now = DateTime.utc(2026, 11, 26);

  final period = BudgetPeriodEntity(
    id: 'p1',
    label: 'Desember 2026',
    startDate: '2026-11-25',
    endDate: '2026-12-24',
    totalIncome: 5000000,
    isClosed: false,
    createdAt: now,
    updatedAt: now,
  );

  final settings = AppSettingsEntity.initial(now).copyWith(
    displayName: 'Budi',
    currentStreak: 7,
  );

  EnvelopeSummary env(
    String id,
    String name, {
    required int allocated,
    required int spent,
    bool flexible = true,
    EnvelopeType type = EnvelopeType.expense,
  }) {
    return EnvelopeSummary(
      envelope: EnvelopeEntity(
        id: id,
        periodId: 'p1',
        name: name,
        envelopeType: type,
        iconKey: 'ic_makan',
        colorToken: 'financeFood',
        allocatedAmount: allocated,
        rolloverInAmount: 0,
        includeInSafeToSpend: flexible,
        sortOrder: 0,
        createdAt: now,
        updatedAt: now,
      ),
      totalSpent: spent,
    );
  }

  final figCraftEnvelopes = <EnvelopeSummary>[
    env('makan', 'Makan', allocated: 1260000, spent: 440000),
    env('jajan', 'Jajan', allocated: 400000, spent: 320000),
    env('bensin', 'Bensin', allocated: 500000, spent: 200000, flexible: false),
    env('reward', 'Self-Reward', allocated: 150000, spent: 180000, type: EnvelopeType.selfReward),
    env('tabungan', 'Tabungan', allocated: 1500000, spent: 0, flexible: false, type: EnvelopeType.savings),
    env('tagihan', 'Tagihan', allocated: 1000000, spent: 750000, flexible: false, type: EnvelopeType.fixedBill),
  ];

  group('dashboardSnapshotProvider', () {
    test('emits FigCraft DashboardSnapshot when all 3 streams resolve', () async {
      final done = Completer<DashboardSnapshot?>();
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 13, 9)),
          activePeriodStreamProvider.overrideWith(
            (ref) => Stream<BudgetPeriodEntity?>.value(period),
          ),
          activeEnvelopesStreamProvider.overrideWith(
            (ref) => Stream<List<EnvelopeSummary>>.value(figCraftEnvelopes),
          ),
          appSettingsStreamProvider.overrideWith(
            (ref) => Stream<AppSettingsEntity>.value(settings),
          ),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen<AsyncValue<DashboardSnapshot?>>(
        dashboardSnapshotProvider,
        (_, next) {
          if (next.hasValue && !done.isCompleted) {
            done.complete(next.value);
          }
        },
        fireImmediately: true,
      );
      addTearDown(sub.close);

      final snap = await done.future.timeout(const Duration(seconds: 3));
      expect(snap, isNotNull);
      expect(snap!.safeToSpendToday, 72500);
      expect(snap.daysUntilPayday, 12);
      expect(snap.totalFlexibleRemaining, 870000);
      expect(snap.streak, 7);
    });

    test('emits AsyncData(null) when activePeriod is null', () async {
      final done = Completer<AsyncValue<DashboardSnapshot?>>();
      final container = ProviderContainer(
        overrides: [
          clockProvider.overrideWithValue(() => DateTime(2026, 12, 13, 9)),
          activePeriodStreamProvider.overrideWith(
            (ref) => Stream<BudgetPeriodEntity?>.value(null),
          ),
          activeEnvelopesStreamProvider.overrideWith(
            (ref) => Stream<List<EnvelopeSummary>>.value(const <EnvelopeSummary>[]),
          ),
          appSettingsStreamProvider.overrideWith(
            (ref) => Stream<AppSettingsEntity>.value(settings),
          ),
        ],
      );
      addTearDown(container.dispose);

      final sub = container.listen<AsyncValue<DashboardSnapshot?>>(
        dashboardSnapshotProvider,
        (_, next) {
          if (!next.isLoading && !done.isCompleted) {
            done.complete(next);
          }
        },
        fireImmediately: true,
      );
      addTearDown(sub.close);

      final resolved = await done.future.timeout(const Duration(seconds: 3));
      expect(resolved.hasValue, isTrue);
      expect(resolved.value, isNull);
    });

    test('propagates AsyncLoading before streams emit and AsyncError when a stream fails',
        () async {
      final pending = StreamController<BudgetPeriodEntity?>();
      addTearDown(pending.close);

      final loadingContainer = ProviderContainer(
        overrides: [
          activePeriodStreamProvider.overrideWith((ref) => pending.stream),
          activeEnvelopesStreamProvider.overrideWith(
            (ref) => Stream<List<EnvelopeSummary>>.value(const <EnvelopeSummary>[]),
          ),
          appSettingsStreamProvider.overrideWith(
            (ref) => Stream<AppSettingsEntity>.value(settings),
          ),
        ],
      );
      addTearDown(loadingContainer.dispose);

      final loadingSub = loadingContainer.listen(dashboardSnapshotProvider, (_, _) {});
      addTearDown(loadingSub.close);
      expect(loadingContainer.read(dashboardSnapshotProvider).isLoading, isTrue);

      final errorDone = Completer<AsyncValue<DashboardSnapshot?>>();
      final errorContainer = ProviderContainer(
        overrides: [
          activePeriodStreamProvider.overrideWith(
            (ref) => Stream<BudgetPeriodEntity?>.error(StateError('db rusak')),
          ),
          activeEnvelopesStreamProvider.overrideWith(
            (ref) => Stream<List<EnvelopeSummary>>.value(const <EnvelopeSummary>[]),
          ),
          appSettingsStreamProvider.overrideWith(
            (ref) => Stream<AppSettingsEntity>.value(settings),
          ),
        ],
      );
      addTearDown(errorContainer.dispose);

      final errorSub = errorContainer.listen<AsyncValue<DashboardSnapshot?>>(
        dashboardSnapshotProvider,
        (_, next) {
          if (next.hasError && !errorDone.isCompleted) {
            errorDone.complete(next);
          }
        },
        fireImmediately: true,
      );
      addTearDown(errorSub.close);

      final errState = await errorDone.future.timeout(const Duration(seconds: 3));
      expect(errState.hasError, isTrue);
    });
  });
}
