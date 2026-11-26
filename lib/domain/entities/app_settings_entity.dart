class AppSettingsEntity {
  final int id;
  final String displayName;
  final int defaultPaydayDay;
  final int defaultMonthlyIncome;
  final int currentStreak;
  final int longestStreak;
  final int streakFreezesLeft;
  final String? lastLoggedDate;
  final String? lastFreezeResetWeek;
  final bool biometricLockEnabled;
  final DateTime? lastBackupAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  const AppSettingsEntity({
    this.id = 1,
    required this.displayName,
    required this.defaultPaydayDay,
    required this.defaultMonthlyIncome,
    required this.currentStreak,
    required this.longestStreak,
    required this.streakFreezesLeft,
    this.lastLoggedDate,
    this.lastFreezeResetWeek,
    required this.biometricLockEnabled,
    this.lastBackupAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory AppSettingsEntity.initial(DateTime nowUtc) {
    return AppSettingsEntity(
      id: 1,
      displayName: 'Sobat Saku',
      defaultPaydayDay: 25,
      defaultMonthlyIncome: 0,
      currentStreak: 0,
      longestStreak: 0,
      streakFreezesLeft: 1,
      biometricLockEnabled: false,
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );
  }

  AppSettingsEntity copyWith({
    String? displayName,
    int? defaultPaydayDay,
    int? defaultMonthlyIncome,
    int? currentStreak,
    int? longestStreak,
    int? streakFreezesLeft,
    String? lastLoggedDate,
    bool clearLastLoggedDate = false,
    String? lastFreezeResetWeek,
    bool? biometricLockEnabled,
    DateTime? lastBackupAt,
    DateTime? updatedAt,
  }) {
    return AppSettingsEntity(
      id: id,
      displayName: displayName ?? this.displayName,
      defaultPaydayDay: defaultPaydayDay ?? this.defaultPaydayDay,
      defaultMonthlyIncome: defaultMonthlyIncome ?? this.defaultMonthlyIncome,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      streakFreezesLeft: streakFreezesLeft ?? this.streakFreezesLeft,
      lastLoggedDate:
          clearLastLoggedDate ? null : (lastLoggedDate ?? this.lastLoggedDate),
      lastFreezeResetWeek: lastFreezeResetWeek ?? this.lastFreezeResetWeek,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      lastBackupAt: lastBackupAt ?? this.lastBackupAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
