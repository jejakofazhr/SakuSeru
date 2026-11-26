import '../../core/utils/payday_date_utils.dart';
import '../entities/app_settings_entity.dart';
import '../entities/budget_period_entity.dart';
import '../entities/envelope_entity.dart';
import 'budget_calculator.dart';

/// Read model rendered by the dashboard; every number comes from [BudgetCalculator].
class DashboardSnapshot {
  final String periodId;
  final String periodLabel;
  final int daysUntilPayday;
  final int safeToSpendToday;
  final int totalFlexibleRemaining;
  final int streak;
  final List<EnvelopeSummary> envelopes;
  final List<EnvelopeSummary> overbudgetEnvelopes;
  final String? mostStrainedEnvelopeId;
  final bool isPeriodOverdue;

  const DashboardSnapshot({
    required this.periodId,
    required this.periodLabel,
    required this.daysUntilPayday,
    required this.safeToSpendToday,
    required this.totalFlexibleRemaining,
    required this.streak,
    required this.envelopes,
    required this.overbudgetEnvelopes,
    required this.mostStrainedEnvelopeId,
    required this.isPeriodOverdue,
  });
}

abstract final class DashboardSnapshotBuilder {
  static DashboardSnapshot build({
    required BudgetPeriodEntity period,
    required List<EnvelopeSummary> envelopes,
    required AppSettingsEntity settings,
    required DateTime today,
  }) {
    final endDate = PaydayDateUtils.parseIsoDate(period.endDate);
    final snapshots = envelopes.map((e) => e.toBalanceSnapshot()).toList();
    final flexibleRemaining = BudgetCalculator.totalFlexibleRemaining(snapshots);

    EnvelopeSummary? mostStrained;
    for (final summary in envelopes) {
      if (!summary.envelope.includeInSafeToSpend) continue;
      if (mostStrained == null || summary.remaining < mostStrained.remaining) {
        mostStrained = summary;
      }
    }

    final todayDate = DateTime(today.year, today.month, today.day);

    return DashboardSnapshot(
      periodId: period.id,
      periodLabel: period.label,
      daysUntilPayday: BudgetCalculator.daysRemaining(
        today: today,
        periodEndDate: endDate,
      ),
      safeToSpendToday: BudgetCalculator.calculateSafeToSpendToday(
        flexibleEnvelopes: snapshots,
        today: today,
        periodEndDate: endDate,
      ),
      totalFlexibleRemaining: flexibleRemaining < 0 ? 0 : flexibleRemaining,
      streak: settings.currentStreak,
      envelopes: envelopes,
      overbudgetEnvelopes: envelopes
          .where((e) => e.health == EnvelopeHealth.overbudget)
          .toList(),
      mostStrainedEnvelopeId: mostStrained?.envelope.id,
      isPeriodOverdue: todayDate.isAfter(endDate),
    );
  }
}
