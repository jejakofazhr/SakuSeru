import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/domain/services/budget_calculator.dart';

void main() {
  group('BudgetCalculator allocation helpers', () {
    test('daysRemaining is inclusive, clamps to 1 on last and past days', () {
      expect(
        BudgetCalculator.daysRemaining(
          today: DateTime(2026, 12, 13, 9),
          periodEndDate: DateTime(2026, 12, 24),
        ),
        12,
      );
      expect(
        BudgetCalculator.daysRemaining(
          today: DateTime(2026, 12, 24, 23, 59),
          periodEndDate: DateTime(2026, 12, 24),
        ),
        1,
      );
      expect(
        BudgetCalculator.daysRemaining(
          today: DateTime(2026, 12, 27),
          periodEndDate: DateTime(2026, 12, 24),
        ),
        1,
      );
    });

    test('totalFlexibleRemaining sums only flexible envelopes and may be negative', () {
      const flexible = <EnvelopeBalanceSnapshot>[
        EnvelopeBalanceSnapshot(
          id: 'makan',
          allocated: 1260000,
          rolloverIn: 0,
          totalSpent: 440000,
          includeInSafeToSpend: true,
        ),
        EnvelopeBalanceSnapshot(
          id: 'reward',
          allocated: 150000,
          rolloverIn: 0,
          totalSpent: 180000,
          includeInSafeToSpend: true,
        ),
        EnvelopeBalanceSnapshot(
          id: 'tabungan',
          allocated: 1500000,
          rolloverIn: 0,
          totalSpent: 0,
          includeInSafeToSpend: false,
        ),
      ];
      expect(BudgetCalculator.totalFlexibleRemaining(flexible), 790000);
      expect(
        BudgetCalculator.totalFlexibleRemaining(const <EnvelopeBalanceSnapshot>[
          EnvelopeBalanceSnapshot(
            id: 'makan',
            allocated: 100000,
            rolloverIn: 0,
            totalSpent: 150000,
            includeInSafeToSpend: true,
          ),
        ]),
        -50000,
      );
    });

    test('unallocatedAmount returns income minus allocations, negative when over-allocated', () {
      expect(
        BudgetCalculator.unallocatedAmount(
          totalIncome: 5000000,
          allocations: const <int>[1200000, 400000],
        ),
        3400000,
      );
      expect(
        BudgetCalculator.unallocatedAmount(
          totalIncome: 1000000,
          allocations: const <int>[800000, 300000],
        ),
        -100000,
      );
    });

    test('splitByWeights uses largest remainder, earlier index wins ties, and always sums to total',
        () {
      expect(
        BudgetCalculator.splitByWeights(total: 5000000, weights: const <int>[50, 30, 20]),
        <int>[2500000, 1500000, 1000000],
      );
      expect(
        BudgetCalculator.splitByWeights(total: 100, weights: const <int>[1, 1, 1]),
        <int>[34, 33, 33],
      );
      expect(
        BudgetCalculator.splitByWeights(total: 1000, weights: const <int>[1]),
        <int>[1000],
      );

      expect(
        () => BudgetCalculator.splitByWeights(total: 100, weights: const <int>[]),
        throwsArgumentError,
      );
      expect(
        () => BudgetCalculator.splitByWeights(total: 100, weights: const <int>[1, -1]),
        throwsArgumentError,
      );
      expect(
        () => BudgetCalculator.splitByWeights(total: 100, weights: const <int>[0, 0]),
        throwsArgumentError,
      );
    });

    test('allocateByBucketWeights applies 50/30/20 over present buckets only', () {
      expect(
        BudgetCalculator.allocateByBucketWeights(
          totalIncome: 5000000,
          envelopeBuckets: const <AllocationBucket>[
            AllocationBucket.needs,
            AllocationBucket.needs,
            AllocationBucket.wants,
            AllocationBucket.savings,
          ],
        ),
        <int>[1250000, 1250000, 1500000, 1000000],
      );
      expect(
        BudgetCalculator.allocateByBucketWeights(
          totalIncome: 800000,
          envelopeBuckets: const <AllocationBucket>[
            AllocationBucket.needs,
            AllocationBucket.wants,
          ],
        ),
        <int>[500000, 300000],
      );

      final nonRound = BudgetCalculator.allocateByBucketWeights(
        totalIncome: 4123457,
        envelopeBuckets: const <AllocationBucket>[
          AllocationBucket.needs,
          AllocationBucket.wants,
          AllocationBucket.savings,
        ],
      );
      expect(nonRound.fold<int>(0, (a, b) => a + b), 4123457);
    });
  });
}
