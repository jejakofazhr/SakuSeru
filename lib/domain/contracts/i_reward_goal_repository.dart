import '../entities/reward_goal_entity.dart';

abstract interface class IRewardGoalRepository {
  Future<List<RewardGoalEntity>> getActiveGoals();

  Stream<List<RewardGoalEntity>> watchActiveGoals();

  Future<RewardGoalEntity?> getById(String id);

  Future<void> saveGoal(RewardGoalEntity goal);

  Future<void> softDeleteGoal(String id, DateTime deletedAtUtc);
}
