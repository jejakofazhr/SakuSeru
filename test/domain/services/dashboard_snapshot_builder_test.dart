import 'package:flutter_test/flutter_test.dart';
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

  final settings = AppSettingsEntity.initial(now).copyWith(currentStreak: 7);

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

  final dashboardEnvelopes = <EnvelopeSummary>[
    env('makan', 'Makan', allocated: 1260000, spent: 440000),
    env('jajan', 'Jajan', allocated: 400000, spent: 320000),
    env('reward', 'Self-Reward', allocated: 150000, spent: 180000, type: EnvelopeType.selfReward),
    env(
      'tabungan',
      'Tabungan',
      allocated: 1500000,
      spent: 0,
      flexible: false,
      type: EnvelopeType.savings,
    ),
  ];

  group('DashboardSnapshotBuilder', () {
    test('matches the FigCraft dashboard numbers: Rp 72.500 safe-to-spend over 12 days', () {
      final snapshot = DashboardSnapshotBuilder.build(
        period: period,
        envelopes: dashboardEnvelopes,
        settings: settings,
        today: DateTime(2026, 12, 13, 9),
      );

      expect(snapshot.periodId, 'p1');
      expect(snapshot.periodLabel, 'Desember 2026');
      expect(snapshot.daysUntilPayday, 12);
      expect(snapshot.safeToSpendToday, 72500);
      expect(snapshot.totalFlexibleRemaining, 870000);
      expect(snapshot.streak, 7);
      expect(snapshot.envelopes.length, 4);
      expect(snapshot.overbudgetEnvelopes.map((e) => e.envelope.id), <String>['reward']);
      expect(snapshot.mostStrainedEnvelopeId, 'reward');
      expect(snapshot.isPeriodOverdue, isFalse);
    });

    test('clamps safe-to-spend and total flexible remaining at 0 when every flexible pos is overspent',
        () {
      final snapshot = DashboardSnapshotBuilder.build(
        period: period,
        envelopes: <EnvelopeSummary>[
          env('makan', 'Makan', allocated: 100000, spent: 150000),
          env('jajan', 'Jajan', allocated: 50000, spent: 90000),
        ],
        settings: settings,
        today: DateTime(2026, 12, 13),
      );

      expect(snapshot.safeToSpendToday, 0);
      expect(snapshot.totalFlexibleRemaining, 0);
      expect(snapshot.mostStrainedEnvelopeId, 'makan');
    });

    test('flags an overdue period and clamps the countdown to 1 day', () {
      final snapshot = DashboardSnapshotBuilder.build(
        period: period,
        envelopes: dashboardEnvelopes,
        settings: settings,
        today: DateTime(2026, 12, 27),
      );

      expect(snapshot.isPeriodOverdue, isTrue);
      expect(snapshot.daysUntilPayday, 1);

      final lastDay = DashboardSnapshotBuilder.build(
        period: period,
        envelopes: dashboardEnvelopes,
        settings: settings,
        today: DateTime(2026, 12, 24, 23, 59),
      );
      expect(lastDay.isPeriodOverdue, isFalse);
    });

    test('has no most-strained envelope when no pos is flexible', () {
      final snapshot = DashboardSnapshotBuilder.build(
        period: period,
        envelopes: <EnvelopeSummary>[
          env('tabungan', 'Tabungan', allocated: 1000000, spent: 0, flexible: false),
        ],
        settings: settings,
        today: DateTime(2026, 12, 13),
      );

      expect(snapshot.mostStrainedEnvelopeId, isNull);
      expect(snapshot.safeToSpendToday, 0);
    });

    test('excludes remaining == 0 envelopes from overbudgetEnvelopes deficit list', () {
      final snapshot = DashboardSnapshotBuilder.build(
        period: period,
        envelopes: <EnvelopeSummary>[
          env('jajan', 'Jajan', allocated: 100000, spent: 100000),
          env('makan', 'Makan', allocated: 500000, spent: 200000),
        ],
        settings: settings,
        today: DateTime(2026, 12, 13),
      );

      expect(snapshot.overbudgetEnvelopes, isEmpty);
    });
  });
}
