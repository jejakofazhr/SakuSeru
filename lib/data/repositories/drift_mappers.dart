import 'package:drift/drift.dart';

import '../../domain/entities/app_settings_entity.dart';
import '../../domain/entities/budget_period_entity.dart';
import '../../domain/entities/envelope_entity.dart';
import '../../domain/entities/merchant_rule_entity.dart';
import '../../domain/entities/reward_goal_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../local/app_database.dart';

abstract final class DriftMappers {
  static DateTime fromEpochMs(int ms) =>
      DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static DateTime? fromNullableEpochMs(int? ms) =>
      ms == null ? null : DateTime.fromMillisecondsSinceEpoch(ms, isUtc: true);

  static int toEpochMs(DateTime dt) => dt.toUtc().millisecondsSinceEpoch;

  static Value<int?> toNullableEpochValue(DateTime? dt) =>
      Value<int?>(dt?.toUtc().millisecondsSinceEpoch);

  static AppSettingsEntity settingsFromRow(AppSettingsTableData row) {
    return AppSettingsEntity(
      id: row.id,
      displayName: row.displayName,
      defaultPaydayDay: row.defaultPaydayDay,
      defaultMonthlyIncome: row.defaultMonthlyIncome,
      currentStreak: row.currentStreak,
      longestStreak: row.longestStreak,
      streakFreezesLeft: row.streakFreezesLeft,
      lastLoggedDate: row.lastLoggedDate,
      lastFreezeResetWeek: row.lastFreezeResetWeek,
      biometricLockEnabled: row.biometricLockEnabled != 0,
      lastBackupAt: fromNullableEpochMs(row.lastBackupAt),
      createdAt: fromEpochMs(row.createdAt),
      updatedAt: fromEpochMs(row.updatedAt),
    );
  }

  static AppSettingsTableCompanion settingsToCompanion(AppSettingsEntity e) {
    return AppSettingsTableCompanion(
      id: Value<int>(e.id),
      displayName: Value<String>(e.displayName),
      defaultPaydayDay: Value<int>(e.defaultPaydayDay),
      defaultMonthlyIncome: Value<int>(e.defaultMonthlyIncome),
      currentStreak: Value<int>(e.currentStreak),
      longestStreak: Value<int>(e.longestStreak),
      streakFreezesLeft: Value<int>(e.streakFreezesLeft),
      lastLoggedDate: Value<String?>(e.lastLoggedDate),
      lastFreezeResetWeek: Value<String?>(e.lastFreezeResetWeek),
      biometricLockEnabled: Value<int>(e.biometricLockEnabled ? 1 : 0),
      lastBackupAt: toNullableEpochValue(e.lastBackupAt),
      createdAt: Value<int>(toEpochMs(e.createdAt)),
      updatedAt: Value<int>(toEpochMs(e.updatedAt)),
    );
  }

  static BudgetPeriodEntity periodFromRow(BudgetPeriodsTableData row) {
    return BudgetPeriodEntity(
      id: row.id,
      label: row.label,
      startDate: row.startDate,
      endDate: row.endDate,
      totalIncome: row.totalIncome,
      isClosed: row.isClosed != 0,
      createdAt: fromEpochMs(row.createdAt),
      updatedAt: fromEpochMs(row.updatedAt),
      deletedAt: fromNullableEpochMs(row.deletedAt),
    );
  }

  static BudgetPeriodsTableCompanion periodToCompanion(BudgetPeriodEntity e) {
    return BudgetPeriodsTableCompanion(
      id: Value<String>(e.id),
      label: Value<String>(e.label),
      startDate: Value<String>(e.startDate),
      endDate: Value<String>(e.endDate),
      totalIncome: Value<int>(e.totalIncome),
      isClosed: Value<int>(e.isClosed ? 1 : 0),
      createdAt: Value<int>(toEpochMs(e.createdAt)),
      updatedAt: Value<int>(toEpochMs(e.updatedAt)),
      deletedAt: toNullableEpochValue(e.deletedAt),
    );
  }

  static EnvelopeEntity envelopeFromRow(EnvelopesTableData row) {
    return EnvelopeEntity(
      id: row.id,
      periodId: row.periodId,
      name: row.name,
      envelopeType: EnvelopeType.fromStorage(row.envelopeType),
      iconKey: row.iconKey,
      colorToken: row.colorToken,
      allocatedAmount: row.allocatedAmount,
      rolloverInAmount: row.rolloverInAmount,
      includeInSafeToSpend: row.includeInSafeToSpend != 0,
      sortOrder: row.sortOrder,
      createdAt: fromEpochMs(row.createdAt),
      updatedAt: fromEpochMs(row.updatedAt),
      deletedAt: fromNullableEpochMs(row.deletedAt),
    );
  }

  static EnvelopesTableCompanion envelopeToCompanion(EnvelopeEntity e) {
    return EnvelopesTableCompanion(
      id: Value<String>(e.id),
      periodId: Value<String>(e.periodId),
      name: Value<String>(e.name),
      envelopeType: Value<String>(e.envelopeType.storageValue),
      iconKey: Value<String>(e.iconKey),
      colorToken: Value<String>(e.colorToken),
      allocatedAmount: Value<int>(e.allocatedAmount),
      rolloverInAmount: Value<int>(e.rolloverInAmount),
      includeInSafeToSpend: Value<int>(e.includeInSafeToSpend ? 1 : 0),
      sortOrder: Value<int>(e.sortOrder),
      createdAt: Value<int>(toEpochMs(e.createdAt)),
      updatedAt: Value<int>(toEpochMs(e.updatedAt)),
      deletedAt: toNullableEpochValue(e.deletedAt),
    );
  }

  static TransactionEntity transactionFromRow(TransactionsTableData row) {
    return TransactionEntity(
      id: row.id,
      periodId: row.periodId,
      txType: TransactionType.fromStorage(row.txType),
      merchantName: row.merchantName,
      totalAmount: row.totalAmount,
      paymentMethod: row.paymentMethod,
      inputSource: InputSource.fromStorage(row.inputSource),
      ocrConfidence: row.ocrConfidence,
      note: row.note,
      occurredAt: fromEpochMs(row.occurredAt),
      createdAt: fromEpochMs(row.createdAt),
      updatedAt: fromEpochMs(row.updatedAt),
      deletedAt: fromNullableEpochMs(row.deletedAt),
    );
  }

  static TransactionsTableCompanion transactionToCompanion(TransactionEntity e) {
    return TransactionsTableCompanion(
      id: Value<String>(e.id),
      periodId: Value<String>(e.periodId),
      txType: Value<String>(e.txType.storageValue),
      merchantName: Value<String>(e.merchantName),
      totalAmount: Value<int>(e.totalAmount),
      paymentMethod: Value<String?>(e.paymentMethod),
      inputSource: Value<String>(e.inputSource.storageValue),
      ocrConfidence: Value<double?>(e.ocrConfidence),
      note: Value<String?>(e.note),
      occurredAt: Value<int>(toEpochMs(e.occurredAt)),
      createdAt: Value<int>(toEpochMs(e.createdAt)),
      updatedAt: Value<int>(toEpochMs(e.updatedAt)),
      deletedAt: toNullableEpochValue(e.deletedAt),
    );
  }

  static TransactionSplitEntity splitFromRow(TransactionSplitsTableData row) {
    return TransactionSplitEntity(
      id: row.id,
      transactionId: row.transactionId,
      envelopeId: row.envelopeId,
      amount: row.amount,
      itemSummary: row.itemSummary,
      createdAt: fromEpochMs(row.createdAt),
      updatedAt: fromEpochMs(row.updatedAt),
      deletedAt: fromNullableEpochMs(row.deletedAt),
    );
  }

  static TransactionSplitsTableCompanion splitToCompanion(
    TransactionSplitEntity e,
  ) {
    return TransactionSplitsTableCompanion(
      id: Value<String>(e.id),
      transactionId: Value<String>(e.transactionId),
      envelopeId: Value<String>(e.envelopeId),
      amount: Value<int>(e.amount),
      itemSummary: Value<String?>(e.itemSummary),
      createdAt: Value<int>(toEpochMs(e.createdAt)),
      updatedAt: Value<int>(toEpochMs(e.updatedAt)),
      deletedAt: toNullableEpochValue(e.deletedAt),
    );
  }

  static MerchantRuleEntity merchantRuleFromRow(
    MerchantCategoryRulesTableData row,
  ) {
    return MerchantRuleEntity(
      id: row.id,
      normalizedMerchant: row.normalizedMerchant,
      preferredEnvelopeName: row.preferredEnvelopeName,
      matchCount: row.matchCount,
      updatedAt: fromEpochMs(row.updatedAt),
    );
  }

  static RewardGoalEntity rewardGoalFromRow(RewardGoalsTableData row) {
    return RewardGoalEntity(
      id: row.id,
      title: row.title,
      iconKey: row.iconKey,
      targetAmount: row.targetAmount,
      savedAmount: row.savedAmount,
      isAchieved: row.isAchieved != 0,
      achievedAt: fromNullableEpochMs(row.achievedAt),
      createdAt: fromEpochMs(row.createdAt),
      updatedAt: fromEpochMs(row.updatedAt),
      deletedAt: fromNullableEpochMs(row.deletedAt),
    );
  }

  static RewardGoalsTableCompanion rewardGoalToCompanion(RewardGoalEntity e) {
    return RewardGoalsTableCompanion(
      id: Value<String>(e.id),
      title: Value<String>(e.title),
      iconKey: Value<String>(e.iconKey),
      targetAmount: Value<int>(e.targetAmount),
      savedAmount: Value<int>(e.savedAmount),
      isAchieved: Value<int>(e.isAchieved ? 1 : 0),
      achievedAt: toNullableEpochValue(e.achievedAt),
      createdAt: Value<int>(toEpochMs(e.createdAt)),
      updatedAt: Value<int>(toEpochMs(e.updatedAt)),
      deletedAt: toNullableEpochValue(e.deletedAt),
    );
  }
}
