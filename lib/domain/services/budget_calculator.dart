enum EnvelopeHealth { safe, warning, overbudget }

/// 50/30/20 template buckets used when splitting a payday income across pos.
enum AllocationBucket { needs, wants, savings }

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
  static const Map<AllocationBucket, int> _bucketWeights = <AllocationBucket, int>{
    AllocationBucket.needs: 50,
    AllocationBucket.wants: 30,
    AllocationBucket.savings: 20,
  };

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

  /// Inclusive count of days from [today] through [periodEndDate], clamped to `1..366`.
  static int daysRemaining({
    required DateTime today,
    required DateTime periodEndDate,
  }) {
    final startOfTodayUtc = DateTime.utc(today.year, today.month, today.day);
    final endOfPeriodUtc = DateTime.utc(
      periodEndDate.year,
      periodEndDate.month,
      periodEndDate.day,
    );
    return (endOfPeriodUtc.difference(startOfTodayUtc).inDays + 1).clamp(1, 366);
  }

  /// Raw sum of remaining balances over flexible envelopes (may be negative).
  static int totalFlexibleRemaining(List<EnvelopeBalanceSnapshot> envelopes) {
    return envelopes
        .where((e) => e.includeInSafeToSpend)
        .fold<int>(0, (sum, e) => sum + e.remaining);
  }

  static int calculateSafeToSpendToday({
    required List<EnvelopeBalanceSnapshot> flexibleEnvelopes,
    required DateTime today,
    required DateTime periodEndDate,
  }) {
    final totalRemaining = totalFlexibleRemaining(flexibleEnvelopes);
    if (totalRemaining <= 0) return 0;

    final daysLeft = daysRemaining(today: today, periodEndDate: periodEndDate);
    return totalRemaining ~/ daysLeft;
  }

  /// Income not yet assigned to any pos (negative when over-allocated).
  static int unallocatedAmount({
    required int totalIncome,
    required Iterable<int> allocations,
  }) {
    return totalIncome - allocations.fold<int>(0, (sum, a) => sum + a);
  }

  /// Splits [total] proportionally to [weights] with the largest-remainder
  /// method (integer math only); ties go to the earlier index, result sums to [total].
  static List<int> splitByWeights({
    required int total,
    required List<int> weights,
  }) {
    if (weights.isEmpty) {
      throw ArgumentError('weights must not be empty');
    }
    if (total < 0) {
      throw ArgumentError('total must not be negative');
    }
    if (weights.any((w) => w < 0)) {
      throw ArgumentError('weights must not contain negative values');
    }
    final weightSum = weights.fold<int>(0, (sum, w) => sum + w);
    if (weightSum <= 0) {
      throw ArgumentError('weights must have a positive sum');
    }

    final shares = <int>[for (final w in weights) total * w ~/ weightSum];
    final remainders = <int>[for (final w in weights) total * w % weightSum];
    final leftover = total - shares.fold<int>(0, (sum, s) => sum + s);

    final order = List<int>.generate(weights.length, (i) => i)
      ..sort((a, b) {
        final byRemainder = remainders[b].compareTo(remainders[a]);
        return byRemainder != 0 ? byRemainder : a.compareTo(b);
      });
    for (int k = 0; k < leftover; k++) {
      shares[order[k]]++;
    }
    return shares;
  }

  /// Applies the 50/30/20 template over only the buckets present in
  /// [envelopeBuckets], then splits each bucket equally among its envelopes.
  /// Result follows the input order and always sums to [totalIncome].
  static List<int> allocateByBucketWeights({
    required int totalIncome,
    required List<AllocationBucket> envelopeBuckets,
  }) {
    if (envelopeBuckets.isEmpty) return const <int>[];

    final presentBuckets = <AllocationBucket>[
      for (final bucket in AllocationBucket.values)
        if (envelopeBuckets.contains(bucket)) bucket,
    ];
    final bucketAmounts = splitByWeights(
      total: totalIncome,
      weights: <int>[for (final b in presentBuckets) _bucketWeights[b]!],
    );

    final result = List<int>.filled(envelopeBuckets.length, 0);
    for (int i = 0; i < presentBuckets.length; i++) {
      final indexes = <int>[
        for (int j = 0; j < envelopeBuckets.length; j++)
          if (envelopeBuckets[j] == presentBuckets[i]) j,
      ];
      final parts = splitByWeights(
        total: bucketAmounts[i],
        weights: List<int>.filled(indexes.length, 1),
      );
      for (int k = 0; k < indexes.length; k++) {
        result[indexes[k]] = parts[k];
      }
    }
    return result;
  }
}
