import 'package:drift/drift.dart';

import '../../domain/contracts/i_period_repository.dart';
import '../../domain/entities/app_settings_entity.dart';
import '../../domain/entities/budget_period_entity.dart';
import '../../domain/entities/envelope_entity.dart';
import '../../domain/entities/reward_goal_entity.dart';
import '../local/app_database.dart';
import 'drift_mappers.dart';

class DriftPeriodRepository implements IPeriodRepository {
  final AppDatabase _db;

  const DriftPeriodRepository(this._db);

  SimpleSelectStatement<$BudgetPeriodsTableTable, BudgetPeriodsTableData>
      _activePeriodQuery() {
    return _db.select(_db.budgetPeriodsTable)
      ..where((t) => t.isClosed.equals(0) & t.deletedAt.isNull())
      ..orderBy(<OrderingTerm Function($BudgetPeriodsTableTable)>[
        (t) => OrderingTerm.desc(t.createdAt),
      ])
      ..limit(1);
  }

  @override
  Future<BudgetPeriodEntity?> getActivePeriod() async {
    final row = await _activePeriodQuery().getSingleOrNull();
    return row == null ? null : DriftMappers.periodFromRow(row);
  }

  @override
  Stream<BudgetPeriodEntity?> watchActivePeriod() {
    return _activePeriodQuery().watchSingleOrNull().map(
          (row) => row == null ? null : DriftMappers.periodFromRow(row),
        );
  }

  @override
  Future<BudgetPeriodEntity?> getById(String id) async {
    final row = await (_db.select(_db.budgetPeriodsTable)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : DriftMappers.periodFromRow(row);
  }

  @override
  Future<void> createPeriodWithEnvelopesAtomic({
    required BudgetPeriodEntity period,
    required List<EnvelopeEntity> envelopes,
    required AppSettingsEntity updatedSettings,
  }) async {
    await _db.transaction(() async {
      await _db
          .into(_db.budgetPeriodsTable)
          .insertOnConflictUpdate(DriftMappers.periodToCompanion(period));

      for (final env in envelopes) {
        await _db
            .into(_db.envelopesTable)
            .insertOnConflictUpdate(DriftMappers.envelopeToCompanion(env));
      }

      await _db.into(_db.appSettingsTable).insertOnConflictUpdate(
            DriftMappers.settingsToCompanion(updatedSettings),
          );
    });
  }

  @override
  Future<void> closePeriodWithRolloverAtomic({
    required String periodId,
    required DateTime closedAtUtc,
    RewardGoalEntity? updatedRewardGoal,
    EnvelopeEntity? updatedTargetEnvelope,
  }) async {
    final closedMs = DriftMappers.toEpochMs(closedAtUtc);
    await _db.transaction(() async {
      await (_db.update(_db.budgetPeriodsTable)
            ..where((t) => t.id.equals(periodId)))
          .write(
        BudgetPeriodsTableCompanion(
          isClosed: const Value<int>(1),
          updatedAt: Value<int>(closedMs),
        ),
      );

      if (updatedRewardGoal != null) {
        await _db.into(_db.rewardGoalsTable).insertOnConflictUpdate(
              DriftMappers.rewardGoalToCompanion(updatedRewardGoal),
            );
      }

      if (updatedTargetEnvelope != null) {
        await _db.into(_db.envelopesTable).insertOnConflictUpdate(
              DriftMappers.envelopeToCompanion(updatedTargetEnvelope),
            );
      }
    });
  }
}
