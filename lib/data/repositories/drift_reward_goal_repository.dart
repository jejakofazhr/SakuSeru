import 'package:drift/drift.dart';

import '../../domain/contracts/i_reward_goal_repository.dart';
import '../../domain/entities/reward_goal_entity.dart';
import '../local/app_database.dart';
import 'drift_mappers.dart';

class DriftRewardGoalRepository implements IRewardGoalRepository {
  final AppDatabase _db;

  const DriftRewardGoalRepository(this._db);

  SimpleSelectStatement<$RewardGoalsTableTable, RewardGoalsTableData>
      _activeGoalsQuery() {
    return _db.select(_db.rewardGoalsTable)
      ..where((t) => t.deletedAt.isNull())
      ..orderBy(<OrderingTerm Function($RewardGoalsTableTable)>[
        (t) => OrderingTerm.asc(t.isAchieved),
        (t) => OrderingTerm.asc(t.createdAt),
      ]);
  }

  @override
  Future<List<RewardGoalEntity>> getActiveGoals() async {
    final rows = await _activeGoalsQuery().get();
    return rows.map(DriftMappers.rewardGoalFromRow).toList();
  }

  @override
  Stream<List<RewardGoalEntity>> watchActiveGoals() {
    return _activeGoalsQuery()
        .watch()
        .map((rows) => rows.map(DriftMappers.rewardGoalFromRow).toList());
  }

  @override
  Future<RewardGoalEntity?> getById(String id) async {
    final row = await (_db.select(_db.rewardGoalsTable)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : DriftMappers.rewardGoalFromRow(row);
  }

  @override
  Future<void> saveGoal(RewardGoalEntity goal) async {
    await _db
        .into(_db.rewardGoalsTable)
        .insertOnConflictUpdate(DriftMappers.rewardGoalToCompanion(goal));
  }

  @override
  Future<void> softDeleteGoal(String id, DateTime deletedAtUtc) async {
    final ms = DriftMappers.toEpochMs(deletedAtUtc);
    await (_db.update(_db.rewardGoalsTable)..where((t) => t.id.equals(id)))
        .write(
      RewardGoalsTableCompanion(
        deletedAt: Value<int?>(ms),
        updatedAt: Value<int>(ms),
      ),
    );
  }
}
