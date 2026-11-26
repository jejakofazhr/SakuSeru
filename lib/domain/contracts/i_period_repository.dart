import '../entities/app_settings_entity.dart';
import '../entities/budget_period_entity.dart';
import '../entities/envelope_entity.dart';
import '../entities/reward_goal_entity.dart';

abstract interface class IPeriodRepository {
  Future<BudgetPeriodEntity?> getActivePeriod();

  Stream<BudgetPeriodEntity?> watchActivePeriod();

  Future<BudgetPeriodEntity?> getById(String id);

  Future<void> createPeriodWithEnvelopesAtomic({
    required BudgetPeriodEntity period,
    required List<EnvelopeEntity> envelopes,
    required AppSettingsEntity updatedSettings,
  });

  Future<void> closePeriodWithRolloverAtomic({
    required String periodId,
    required DateTime closedAtUtc,
    RewardGoalEntity? updatedRewardGoal,
    EnvelopeEntity? updatedTargetEnvelope,
  });
}
