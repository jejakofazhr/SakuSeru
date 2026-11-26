import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/data/local/app_database.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase.inMemory();
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase v1 Schema & Constraints', () {
    test('seeds singleton app_settings row id=1 on open', () async {
      final rows = await db.select(db.appSettingsTable).get();
      expect(rows, hasLength(1));
      expect(rows.single.id, 1);
      expect(rows.single.displayName, 'Sobat Saku');
      expect(rows.single.defaultPaydayDay, 25);
      expect(rows.single.streakFreezesLeft, 1);
      expect(rows.single.biometricLockEnabled, 0);
    });

    test('creates all 7 tables and 4 partial indexes from docs/database.md', () async {
      final tableRows = await db
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'table'")
          .get();
      final tableNames = tableRows.map((r) => r.read<String>('name')).toSet();
      expect(
        tableNames,
        containsAll(<String>[
          'app_settings',
          'budget_periods',
          'envelopes',
          'transactions',
          'transaction_splits',
          'merchant_category_rules',
          'reward_goals',
        ]),
      );

      final indexRows = await db
          .customSelect("SELECT name FROM sqlite_master WHERE type = 'index'")
          .get();
      final indexNames = indexRows.map((r) => r.read<String>('name')).toSet();
      expect(
        indexNames,
        containsAll(<String>[
          'idx_envelopes_period',
          'idx_transactions_period_date',
          'idx_splits_tx',
          'idx_splits_envelope',
        ]),
      );
    });

    test('enforces PRAGMA foreign_keys = ON on invalid split references', () async {
      final fkRow = await db.customSelect('PRAGMA foreign_keys;').getSingle();
      expect(fkRow.read<int>('foreign_keys'), 1);

      expect(
        () => db.into(db.transactionSplitsTable).insert(
              TransactionSplitsTableCompanion.insert(
                id: 'split-orphan',
                transactionId: 'missing-tx',
                envelopeId: 'missing-env',
                amount: 10000,
                createdAt: 1700000000000,
                updatedAt: 1700000000000,
              ),
            ),
        throwsA(anything),
      );
    });
  });
}
