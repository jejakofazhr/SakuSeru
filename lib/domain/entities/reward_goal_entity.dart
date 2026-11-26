class RewardGoalEntity {
  final String id;
  final String title;
  final String iconKey;
  final int targetAmount;
  final int savedAmount;
  final bool isAchieved;
  final DateTime? achievedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const RewardGoalEntity({
    required this.id,
    required this.title,
    required this.iconKey,
    required this.targetAmount,
    required this.savedAmount,
    required this.isAchieved,
    this.achievedAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  RewardGoalEntity copyWith({
    String? title,
    String? iconKey,
    int? targetAmount,
    int? savedAmount,
    bool? isAchieved,
    DateTime? achievedAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return RewardGoalEntity(
      id: id,
      title: title ?? this.title,
      iconKey: iconKey ?? this.iconKey,
      targetAmount: targetAmount ?? this.targetAmount,
      savedAmount: savedAmount ?? this.savedAmount,
      isAchieved: isAchieved ?? this.isAchieved,
      achievedAt: achievedAt ?? this.achievedAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}
