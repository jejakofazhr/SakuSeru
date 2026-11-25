import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/domain/services/budget_calculator.dart';

void main() {
  group('BudgetCalculator', () {
    test('evaluates safe (>25%), warning (<=25%), and overbudget (<=0)', () {
      expect(
        BudgetCalculator.remainingAmount(allocated: 1200000, rolloverIn: 60000, totalSpent: 440000),
        820000,
      );
      expect(
        BudgetCalculator.evaluateHealth(allocated: 100000, rolloverIn: 0, totalSpent: 74999),
        EnvelopeHealth.safe,
      );
      expect(
        BudgetCalculator.evaluateHealth(allocated: 100000, rolloverIn: 0, totalSpent: 75000),
        EnvelopeHealth.warning,
      );
      expect(
        BudgetCalculator.evaluateHealth(allocated: 100000, rolloverIn: 0, totalSpent: 100000),
        EnvelopeHealth.overbudget,
      );
      expect(
        BudgetCalculator.evaluateHealth(allocated: 150000, rolloverIn: 0, totalSpent: 180000),
        EnvelopeHealth.overbudget,
      );
    });

    test('guards zero or negative effective limit without NaN or Infinity', () {
      expect(
        BudgetCalculator.remainingRatio(allocated: 0, rolloverIn: 0, totalSpent: 0),
        0.0,
      );
      expect(
        BudgetCalculator.remainingRatio(allocated: 0, rolloverIn: -20000, totalSpent: 0),
        0.0,
      );
      expect(
        BudgetCalculator.evaluateHealth(allocated: 0, rolloverIn: -20000, totalSpent: 0),
        EnvelopeHealth.overbudget,
      );
    });

    test('calculates Safe-to-Spend excluding non-flexible envelopes and handling last/past day', () {
      const envelopes = <EnvelopeBalanceSnapshot>[
        EnvelopeBalanceSnapshot(
          id: 'makan',
          allocated: 1200000,
          rolloverIn: 60000,
          totalSpent: 440000,
          includeInSafeToSpend: true,
        ),
        EnvelopeBalanceSnapshot(
          id: 'jajan',
          allocated: 400000,
          rolloverIn: 0,
          totalSpent: 320000,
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

      expect(envelopes.first.remaining, 820000);

      // 870.000 / 12 days (Nov 26..Dec 7 inclusive) = 72.500
      expect(
        BudgetCalculator.calculateSafeToSpendToday(
          flexibleEnvelopes: envelopes,
          today: DateTime(2026, 11, 26, 14, 30),
          periodEndDate: DateTime(2026, 12, 7),
        ),
        72500,
      );

      // Last day of period: daysLeft == 1 -> full 870.000
      expect(
        BudgetCalculator.calculateSafeToSpendToday(
          flexibleEnvelopes: envelopes,
          today: DateTime(2026, 12, 7, 23, 59),
          periodEndDate: DateTime(2026, 12, 7),
        ),
        870000,
      );

      // Past periodEndDate: clamps daysLeft to 1 -> 870.000
      expect(
        BudgetCalculator.calculateSafeToSpendToday(
          flexibleEnvelopes: envelopes,
          today: DateTime(2026, 12, 9),
          periodEndDate: DateTime(2026, 12, 7),
        ),
        870000,
      );

      // Total flexible <= 0 -> clamps to 0
      expect(
        BudgetCalculator.calculateSafeToSpendToday(
          flexibleEnvelopes: const <EnvelopeBalanceSnapshot>[
            EnvelopeBalanceSnapshot(
              id: 'makan',
              allocated: 100000,
              rolloverIn: 0,
              totalSpent: 150000,
              includeInSafeToSpend: true,
            ),
          ],
          today: DateTime(2026, 11, 26),
          periodEndDate: DateTime(2026, 12, 7),
        ),
        0,
      );
    });
  });
}
