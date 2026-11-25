enum EnvelopeHealth { safe, warning, overbudget }

class EnvelopeBalanceSnapshot {
  final String id;
  final int allocated;
  final int rolloverIn;
  final int totalSpent;
  final bool includeInSafeToSpend;

  const EnvelopeBalanceSnapshot({
    required this.id,
    required this.allocated,
    required this.rolloverIn,
    required this.totalSpent,
    required this.includeInSafeToSpend,
  });

  int get remaining => BudgetCalculator.remainingAmount(
        allocated: allocated,
        rolloverIn: rolloverIn,
        totalSpent: totalSpent,
      );
}

/// Single Source of Truth for all SakuSeru financial formulas (`docs/architecture.md` §4.E).
abstract final class BudgetCalculator {
  static int remainingAmount({
    required int allocated,
    required int rolloverIn,
    required int totalSpent,
  }) =>
      (allocated + rolloverIn) - totalSpent;

  static double remainingRatio({
    required int allocated,
    required int rolloverIn,
    required int totalSpent,
  }) {
    final limit = allocated + rolloverIn;
    if (limit <= 0) return 0.0;
    final rem = remainingAmount(
      allocated: allocated,
      rolloverIn: rolloverIn,
      totalSpent: totalSpent,
    );
    return (rem / limit).clamp(0.0, 1.0);
  }

  static EnvelopeHealth evaluateHealth({
    required int allocated,
    required int rolloverIn,
    required int totalSpent,
  }) {
    final rem = remainingAmount(
      allocated: allocated,
      rolloverIn: rolloverIn,
      totalSpent: totalSpent,
    );
    if (rem <= 0) return EnvelopeHealth.overbudget;
    final ratio = remainingRatio(
      allocated: allocated,
      rolloverIn: rolloverIn,
      totalSpent: totalSpent,
    );
    return ratio <= 0.25 ? EnvelopeHealth.warning : EnvelopeHealth.safe;
  }

  static int calculateSafeToSpendToday({
    required List<EnvelopeBalanceSnapshot> flexibleEnvelopes,
    required DateTime today,
    required DateTime periodEndDate,
  }) {
    final totalFlexibleRemaining = flexibleEnvelopes
        .where((e) => e.includeInSafeToSpend)
        .fold<int>(0, (sum, e) => sum + e.remaining);

    if (totalFlexibleRemaining <= 0) return 0;

    final startOfTodayUtc = DateTime.utc(today.year, today.month, today.day);
    final endOfPeriodUtc = DateTime.utc(
      periodEndDate.year,
      periodEndDate.month,
      periodEndDate.day,
    );
    final daysLeft = (endOfPeriodUtc.difference(startOfTodayUtc).inDays + 1).clamp(1, 366);
    return totalFlexibleRemaining ~/ daysLeft;
  }
}
