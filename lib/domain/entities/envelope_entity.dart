import '../services/budget_calculator.dart';

enum EnvelopeType {
  expense('expense'),
  savings('savings'),
  selfReward('self_reward'),
  fixedBill('fixed_bill');

  final String storageValue;

  const EnvelopeType(this.storageValue);

  static EnvelopeType fromStorage(String raw) {
    for (final value in EnvelopeType.values) {
      if (value.storageValue == raw) return value;
    }
    return EnvelopeType.expense;
  }
}

class EnvelopeEntity {
  final String id;
  final String periodId;
  final String name;
  final EnvelopeType envelopeType;
  final String iconKey;
  final String colorToken;
  final int allocatedAmount;
  final int rolloverInAmount;
  final bool includeInSafeToSpend;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const EnvelopeEntity({
    required this.id,
    required this.periodId,
    required this.name,
    required this.envelopeType,
    required this.iconKey,
    required this.colorToken,
    required this.allocatedAmount,
    required this.rolloverInAmount,
    required this.includeInSafeToSpend,
    required this.sortOrder,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  EnvelopeEntity copyWith({
    String? name,
    EnvelopeType? envelopeType,
    String? iconKey,
    String? colorToken,
    int? allocatedAmount,
    int? rolloverInAmount,
    bool? includeInSafeToSpend,
    int? sortOrder,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return EnvelopeEntity(
      id: id,
      periodId: periodId,
      name: name ?? this.name,
      envelopeType: envelopeType ?? this.envelopeType,
      iconKey: iconKey ?? this.iconKey,
      colorToken: colorToken ?? this.colorToken,
      allocatedAmount: allocatedAmount ?? this.allocatedAmount,
      rolloverInAmount: rolloverInAmount ?? this.rolloverInAmount,
      includeInSafeToSpend: includeInSafeToSpend ?? this.includeInSafeToSpend,
      sortOrder: sortOrder ?? this.sortOrder,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}

class EnvelopeSummary {
  final EnvelopeEntity envelope;
  final int totalSpent;

  const EnvelopeSummary({
    required this.envelope,
    required this.totalSpent,
  });

  int get remaining => BudgetCalculator.remainingAmount(
        allocated: envelope.allocatedAmount,
        rolloverIn: envelope.rolloverInAmount,
        totalSpent: totalSpent,
      );

  double get remainingRatio => BudgetCalculator.remainingRatio(
        allocated: envelope.allocatedAmount,
        rolloverIn: envelope.rolloverInAmount,
        totalSpent: totalSpent,
      );

  EnvelopeHealth get health => BudgetCalculator.evaluateHealth(
        allocated: envelope.allocatedAmount,
        rolloverIn: envelope.rolloverInAmount,
        totalSpent: totalSpent,
      );

  EnvelopeBalanceSnapshot toBalanceSnapshot() {
    return EnvelopeBalanceSnapshot(
      id: envelope.id,
      allocated: envelope.allocatedAmount,
      rolloverIn: envelope.rolloverInAmount,
      totalSpent: totalSpent,
      includeInSafeToSpend: envelope.includeInSafeToSpend,
    );
  }
}
