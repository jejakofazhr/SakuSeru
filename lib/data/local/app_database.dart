import 'dart:io';

import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import 'tables/sakuseru_tables.dart';

part 'app_database.g.dart';

@DriftDatabase(
  tables: <Type>[
    AppSettingsTable,
    BudgetPeriodsTable,
    EnvelopesTable,
    TransactionsTable,
    TransactionSplitsTable,
    MerchantCategoryRulesTable,
    RewardGoalsTable,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  factory AppDatabase.inMemory() {
    return AppDatabase(NativeDatabase.memory());
  }

  static Future<AppDatabase> openDefault() async {
    final dir = await getApplicationDocumentsDirectory();
    final dbFile = File(p.join(dir.path, 'sakuseru.sqlite'));
    return AppDatabase(NativeDatabase.createInBackground(dbFile));
  }

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (Migrator m) async {
          await m.createAll();
          await _createPartialIndexes();
          await _ensureDefaultSettingsRow();
        },
        beforeOpen: (OpeningDetails details) async {
          await customStatement('PRAGMA foreign_keys = ON;');
          if (!details.wasCreated) {
            await _ensureDefaultSettingsRow();
          }
        },
      );

  Future<void> _createPartialIndexes() async {
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_envelopes_period '
      'ON envelopes(period_id) WHERE deleted_at IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_transactions_period_date '
      'ON transactions(period_id, occurred_at DESC) WHERE deleted_at IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_splits_tx '
      'ON transaction_splits(transaction_id) WHERE deleted_at IS NULL;',
    );
    await customStatement(
      'CREATE INDEX IF NOT EXISTS idx_splits_envelope '
      'ON transaction_splits(envelope_id) WHERE deleted_at IS NULL;',
    );
  }

  Future<void> _ensureDefaultSettingsRow() async {
    final nowMs = DateTime.now().toUtc().millisecondsSinceEpoch;
    await customStatement(
      "INSERT OR IGNORE INTO app_settings "
      "(id, display_name, default_payday_day, default_monthly_income, "
      "current_streak, longest_streak, streak_freezes_left, biometric_lock_enabled, "
      "created_at, updated_at) "
      "VALUES (1, 'Sobat Saku', 25, 0, 0, 0, 1, 0, $nowMs, $nowMs);",
    );
  }
}
