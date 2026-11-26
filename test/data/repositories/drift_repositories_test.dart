import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/data/local/app_database.dart';
import 'package:sakuseru/data/repositories/drift_envelope_repository.dart';
import 'package:sakuseru/data/repositories/drift_merchant_rule_repository.dart';
import 'package:sakuseru/data/repositories/drift_period_repository.dart';
import 'package:sakuseru/data/repositories/drift_reward_goal_repository.dart';
import 'package:sakuseru/data/repositories/drift_settings_repository.dart';
import 'package:sakuseru/data/repositories/drift_transaction_repository.dart';
import 'package:sakuseru/domain/entities/budget_period_entity.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/reward_goal_entity.dart';
import 'package:sakuseru/domain/entities/transaction_entity.dart';

void main() {
  late AppDatabase db;
  late DriftSettingsRepository settingsRepo;
  late DriftPeriodRepository periodRepo;
  late DriftEnvelopeRepository envelopeRepo;
  late DriftTransactionRepository txRepo;
  late DriftMerchantRuleRepository ruleRepo;
  late DriftRewardGoalRepository goalRepo;

  final now = DateTime.utc(2026, 11, 26, 8, 0);

  setUp(() {
    db = AppDatabase.inMemory();
    settingsRepo = DriftSettingsRepository(db);
    periodRepo = DriftPeriodRepository(db);
    envelopeRepo = DriftEnvelopeRepository(db);
    txRepo = DriftTransactionRepository(db);
    ruleRepo = DriftMerchantRuleRepository(db);
    goalRepo = DriftRewardGoalRepository(db);
  });

  tearDown(() async {
    await db.close();
  });

  group('Drift Concrete Repositories', () {
    test('atomic period creation, multi-split undo/restore, and zero double-deduction on transfer',
        () async {
      final initialSettings = await settingsRepo.getSettings();
      await periodRepo.createPeriodWithEnvelopesAtomic(
        period: BudgetPeriodEntity(
          id: 'p1',
          label: 'Desember 2026',
          startDate: '2026-11-25',
          endDate: '2026-12-24',
          totalIncome: 5000000,
          isClosed: false,
          createdAt: now,
          updatedAt: now,
        ),
        envelopes: <EnvelopeEntity>[
          EnvelopeEntity(
            id: 'env-makan',
            periodId: 'p1',
            name: 'Makan',
            envelopeType: EnvelopeType.expense,
            iconKey: 'ic_makan',
            colorToken: 'financeFood',
            allocatedAmount: 1200000,
            rolloverInAmount: 0,
            includeInSafeToSpend: true,
            sortOrder: 0,
            createdAt: now,
            updatedAt: now,
          ),
          EnvelopeEntity(
            id: 'env-jajan',
            periodId: 'p1',
            name: 'Jajan',
            envelopeType: EnvelopeType.expense,
            iconKey: 'ic_jajan',
            colorToken: 'financeSnack',
            allocatedAmount: 400000,
            rolloverInAmount: 0,
            includeInSafeToSpend: true,
            sortOrder: 1,
            createdAt: now,
            updatedAt: now,
          ),
        ],
        updatedSettings: initialSettings.copyWith(
          displayName: 'Budi',
          defaultMonthlyIncome: 5000000,
          updatedAt: now,
        ),
      );

      expect((await settingsRepo.getSettings()).displayName, 'Budi');
      expect((await periodRepo.getActivePeriod())?.id, 'p1');

      final initialSummaries = await envelopeRepo.watchSummariesByPeriod('p1').first;
      expect(initialSummaries.map((s) => s.totalSpent), <int>[0, 0]);

      // 1. Multi-split expense save
      await txRepo.saveTransactionAtomic(
        TransactionEntity(
          id: 'tx-1',
          periodId: 'p1',
          txType: TransactionType.expense,
          merchantName: 'Indomaret',
          totalAmount: 75000,
          inputSource: InputSource.scanReceipt,
          occurredAt: now,
          createdAt: now,
          updatedAt: now,
        ),
        <TransactionSplitEntity>[
          TransactionSplitEntity(
            id: 'sp-1',
            transactionId: 'tx-1',
            envelopeId: 'env-makan',
            amount: 50000,
            itemSummary: 'Roti & Telur',
            createdAt: now,
            updatedAt: now,
          ),
          TransactionSplitEntity(
            id: 'sp-2',
            transactionId: 'tx-1',
            envelopeId: 'env-jajan',
            amount: 25000,
            itemSummary: 'Kopi Kaleng',
            createdAt: now,
            updatedAt: now,
          ),
        ],
      );

      final afterSave = await envelopeRepo.getSummariesByPeriod('p1');
      expect(afterSave[0].totalSpent, 50000);
      expect(afterSave[1].totalSpent, 25000);

      // 2. Soft-delete (Undo) hides from summaries & period stream
      await txRepo.softDeleteTransaction('tx-1', now.add(const Duration(seconds: 2)));
      final afterUndo = await envelopeRepo.getSummariesByPeriod('p1');
      expect(afterUndo[0].totalSpent, 0);
      expect(afterUndo[1].totalSpent, 0);
      expect(await txRepo.watchByPeriod('p1').first, isEmpty);

      // 3. Restore brings both parent transaction and all splits back
      await txRepo.restoreTransaction('tx-1', now.add(const Duration(seconds: 3)));
      final afterRestore = await envelopeRepo.getSummariesByPeriod('p1');
      expect(afterRestore[0].totalSpent, 50000);
      expect(afterRestore[1].totalSpent, 25000);
      expect((await txRepo.watchByPeriod('p1').first).single.splits, hasLength(2));

      // 4. Transfer 15.000 from Makan to Jajan -> shifts rolloverInAmount ONLY, never totalSpent
      await envelopeRepo.transferRolloverAtomic(
        fromEnvelopeId: 'env-makan',
        toEnvelopeId: 'env-jajan',
        amount: 15000,
        auditTransaction: TransactionEntity(
          id: 'tx-transfer',
          periodId: 'p1',
          txType: TransactionType.envelopeTransfer,
          merchantName: 'Pinjam dari Makan ke Jajan',
          totalAmount: 15000,
          inputSource: InputSource.manual,
          occurredAt: now.add(const Duration(minutes: 1)),
          createdAt: now.add(const Duration(minutes: 1)),
          updatedAt: now.add(const Duration(minutes: 1)),
        ),
        auditSplit: TransactionSplitEntity(
          id: 'sp-transfer',
          transactionId: 'tx-transfer',
          envelopeId: 'env-jajan',
          amount: 15000,
          itemSummary: 'Transfer antar pos',
          createdAt: now.add(const Duration(minutes: 1)),
          updatedAt: now.add(const Duration(minutes: 1)),
        ),
      );

      final afterTransfer = await envelopeRepo.getSummariesByPeriod('p1');
      expect(afterTransfer[0].envelope.rolloverInAmount, -15000);
      expect(afterTransfer[0].totalSpent, 50000);
      expect(afterTransfer[0].remaining, 1200000 - 15000 - 50000);

      expect(afterTransfer[1].envelope.rolloverInAmount, 15000);
      expect(afterTransfer[1].totalSpent, 25000);
      expect(afterTransfer[1].remaining, 400000 + 15000 - 25000);
    });

    test('upserts merchant rules incrementing matchCount and closes period with reward rollover',
        () async {
      await ruleRepo.learnRule(
        normalizedMerchant: 'kopi kenangan',
        preferredEnvelopeName: 'Jajan',
        nowUtc: now,
      );
      expect((await ruleRepo.findByNormalizedMerchant('kopi kenangan'))?.matchCount, 1);

      await ruleRepo.learnRule(
        normalizedMerchant: 'kopi kenangan',
        preferredEnvelopeName: 'Jajan',
        nowUtc: now.add(const Duration(hours: 1)),
      );
      expect((await ruleRepo.findByNormalizedMerchant('kopi kenangan'))?.matchCount, 2);

      final goal = RewardGoalEntity(
        id: 'goal-1',
        title: 'Sepatu Lari',
        iconKey: 'ic_self_reward',
        targetAmount: 500000,
        savedAmount: 100000,
        isAchieved: false,
        createdAt: now,
        updatedAt: now,
      );
      await goalRepo.saveGoal(goal);

      final settings = await settingsRepo.getSettings();
      await periodRepo.createPeriodWithEnvelopesAtomic(
        period: BudgetPeriodEntity(
          id: 'p-close',
          label: 'November 2026',
          startDate: '2026-10-25',
          endDate: '2026-11-24',
          totalIncome: 3000000,
          isClosed: false,
          createdAt: now,
          updatedAt: now,
        ),
        envelopes: const <EnvelopeEntity>[],
        updatedSettings: settings,
      );

      await periodRepo.closePeriodWithRolloverAtomic(
        periodId: 'p-close',
        closedAtUtc: now.add(const Duration(days: 1)),
        updatedRewardGoal: goal.copyWith(
          savedAmount: 500000,
          isAchieved: true,
          achievedAt: now.add(const Duration(days: 1)),
          updatedAt: now.add(const Duration(days: 1)),
        ),
      );

      expect(await periodRepo.getActivePeriod(), isNull);
      final updatedGoal = await goalRepo.getById('goal-1');
      expect(updatedGoal?.savedAmount, 500000);
      expect(updatedGoal?.isAchieved, isTrue);
    });
  });
}
