class BudgetPeriodEntity {
  final String id;
  final String label;
  final String startDate;
  final String endDate;
  final int totalIncome;
  final bool isClosed;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const BudgetPeriodEntity({
    required this.id,
    required this.label,
    required this.startDate,
    required this.endDate,
    required this.totalIncome,
    required this.isClosed,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  BudgetPeriodEntity copyWith({
    String? label,
    String? startDate,
    String? endDate,
    int? totalIncome,
    bool? isClosed,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return BudgetPeriodEntity(
      id: id,
      label: label ?? this.label,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      totalIncome: totalIncome ?? this.totalIncome,
      isClosed: isClosed ?? this.isClosed,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}
