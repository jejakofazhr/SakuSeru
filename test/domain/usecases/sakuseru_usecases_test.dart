import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/errors/app_exception.dart';
import 'package:sakuseru/data/local/app_database.dart';
import 'package:sakuseru/data/repositories/drift_envelope_repository.dart';
import 'package:sakuseru/data/repositories/drift_merchant_rule_repository.dart';
import 'package:sakuseru/data/repositories/drift_period_repository.dart';
import 'package:sakuseru/data/repositories/drift_reward_goal_repository.dart';
import 'package:sakuseru/data/repositories/drift_settings_repository.dart';
import 'package:sakuseru/data/repositories/drift_transaction_repository.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/reward_goal_entity.dart';
import 'package:sakuseru/domain/entities/transaction_draft.dart';
import 'package:sakuseru/domain/entities/transaction_entity.dart';
import 'package:sakuseru/domain/usecases/allocate_payday_usecase.dart';
import 'package:sakuseru/domain/usecases/close_period_rollover_usecase.dart';
import 'package:sakuseru/domain/usecases/record_transaction_usecase.dart';
import 'package:sakuseru/domain/usecases/transfer_envelope_usecase.dart';

void main() {
  late AppDatabase db;
  late DriftSettingsRepository settingsRepo;
  late DriftPeriodRepository periodRepo;
  late DriftEnvelopeRepository envelopeRepo;
  late DriftTransactionRepository txRepo;
  late DriftMerchantRuleRepository ruleRepo;
  late DriftRewardGoalRepository goalRepo;

  late AllocatePaydayUseCase allocatePayday;
  late RecordTransactionUseCase recordTx;
  late TransferEnvelopeUseCase transferEnvelope;
  late ClosePeriodRolloverUseCase closeRollover;

  setUp(() {
    db = AppDatabase.inMemory();
    settingsRepo = DriftSettingsRepository(db);
    periodRepo = DriftPeriodRepository(db);
    envelopeRepo = DriftEnvelopeRepository(db);
    txRepo = DriftTransactionRepository(db);
    ruleRepo = DriftMerchantRuleRepository(db);
    goalRepo = DriftRewardGoalRepository(db);

    allocatePayday = AllocatePaydayUseCase(
      periodRepository: periodRepo,
      settingsRepository: settingsRepo,
    );
    recordTx = RecordTransactionUseCase(
      transactionRepository: txRepo,
      envelopeRepository: envelopeRepo,
      merchantRuleRepository: ruleRepo,
      settingsRepository: settingsRepo,
    );
    transferEnvelope = TransferEnvelopeUseCase(
      envelopeRepository: envelopeRepo,
    );
    closeRollover = ClosePeriodRolloverUseCase(
      periodRepository: periodRepo,
      envelopeRepository: envelopeRepo,
      rewardGoalRepository: goalRepo,
    );
  });

  tearDown(() async {
    await db.close();
  });

  group('SakuSeru Single-Door UseCases', () {
    test('end-to-end payday setup, ledger guard, learning, undo/restore, rescue transfer, and rollover',
        () async {
      // 1. AllocatePaydayUseCase rejects over-allocated envelopes
      expect(
        () => allocatePayday.execute(
          AllocatePaydayInput(
            displayName: 'Budi',
            totalIncome: 1000000,
            paydayDay: 25,
            referenceDate: DateTime(2026, 11, 26),
            periodLabel: 'Desember 2026',
            envelopes: const <EnvelopeAllocationDraft>[
              EnvelopeAllocationDraft(
                name: 'Makan',
                type: EnvelopeType.expense,
                iconKey: 'ic_makan',
                colorToken: 'financeFood',
                allocatedAmount: 1500000,
                includeInSafeToSpend: true,
              ),
            ],
          ),
        ),
        throwsA(isA<DomainValidationException>()),
      );

      // Valid Rp 5.000.000 cycle
      final period = await allocatePayday.execute(
        AllocatePaydayInput(
          displayName: 'Budi',
          totalIncome: 5000000,
          paydayDay: 25,
          referenceDate: DateTime(2026, 11, 26),
          periodLabel: 'Desember 2026',
          envelopes: const <EnvelopeAllocationDraft>[
            EnvelopeAllocationDraft(
              name: 'Makan',
              type: EnvelopeType.expense,
              iconKey: 'ic_makan',
              colorToken: 'financeFood',
              allocatedAmount: 1200000,
              includeInSafeToSpend: true,
            ),
            EnvelopeAllocationDraft(
              name: 'Jajan',
              type: EnvelopeType.expense,
              iconKey: 'ic_jajan',
              colorToken: 'financeSnack',
              allocatedAmount: 400000,
              includeInSafeToSpend: true,
            ),
            EnvelopeAllocationDraft(
              name: 'Self-Reward',
              type: EnvelopeType.selfReward,
              iconKey: 'ic_self_reward',
              colorToken: 'financeReward',
              allocatedAmount: 300000,
              includeInSafeToSpend: true,
            ),
            EnvelopeAllocationDraft(
              name: 'Tabungan',
              type: EnvelopeType.savings,
              iconKey: 'ic_tabungan',
              colorToken: 'financeSavings',
              allocatedAmount: 3100000,
              includeInSafeToSpend: false,
            ),
          ],
        ),
      );
      expect(period.startDate, '2026-11-25');
      expect(period.endDate, '2026-12-24');

      final envs = await envelopeRepo.getSummariesByPeriod(period.id);
      final makanId = envs.firstWhere((e) => e.envelope.name == 'Makan').envelope.id;
      final jajanId = envs.firstWhere((e) => e.envelope.name == 'Jajan').envelope.id;

      // 2. RecordTransactionUseCase rejects mismatched split sums
      expect(
        () => recordTx.execute(
          ConfirmedTransactionInput(
            periodId: period.id,
            merchantName: 'Indomaret',
            totalAmount: 50000,
            source: InputSource.scanReceipt,
            occurredAt: DateTime(2026, 11, 26, 12, 0),
            splits: <ConfirmedSplitInput>[
              ConfirmedSplitInput(envelopeId: makanId, amount: 30000),
              ConfirmedSplitInput(envelopeId: jajanId, amount: 15000),
            ],
          ),
        ),
        throwsA(isA<LedgerIntegrityException>()),
      );

      // 3. RecordTransactionUseCase saves, learns rule by preferredEnvelopeName, updates streak, supports Undo & Restore
      final txId = await recordTx.execute(
        ConfirmedTransactionInput(
          periodId: period.id,
          merchantName: 'PT. Kopi Kenangan #0042',
          totalAmount: 28000,
          source: InputSource.scanReceipt,
          occurredAt: DateTime(2026, 11, 26, 14, 20),
          splits: <ConfirmedSplitInput>[
            ConfirmedSplitInput(envelopeId: jajanId, amount: 28000),
          ],
        ),
      );

      expect((await settingsRepo.getSettings()).currentStreak, 1);
      final learned = await ruleRepo.findByNormalizedMerchant('kopi kenangan');
      expect(learned?.preferredEnvelopeName, 'Jajan');

      await recordTx.undoTransaction(txId);
      final afterUndo = await envelopeRepo.getSummariesByPeriod(period.id);
      expect(afterUndo.firstWhere((e) => e.envelope.id == jajanId).remaining, 400000);

      await recordTx.restoreTransaction(txId);
      final afterRestore = await envelopeRepo.getSummariesByPeriod(period.id);
      expect(afterRestore.firstWhere((e) => e.envelope.id == jajanId).remaining, 372000);

      // 4. Push Jajan overbudget (-15.000) and rescue from Makan via TransferEnvelopeUseCase
      await recordTx.execute(
        ConfirmedTransactionInput(
          periodId: period.id,
          merchantName: 'Nongkrong Akhir Pekan',
          totalAmount: 387000,
          source: InputSource.manual,
          occurredAt: DateTime(2026, 11, 27, 19, 0),
          splits: <ConfirmedSplitInput>[
            ConfirmedSplitInput(envelopeId: jajanId, amount: 387000),
          ],
        ),
      );

      final beforeRescue = await envelopeRepo.getSummariesByPeriod(period.id);
      expect(beforeRescue.firstWhere((e) => e.envelope.id == jajanId).remaining, -15000);

      // Rejects transfer exceeding Makan's remaining 1.200.000
      expect(
        () => transferEnvelope.execute(
          periodId: period.id,
          fromEnvelopeId: makanId,
          toEnvelopeId: jajanId,
          amount: 2000000,
        ),
        throwsA(isA<DomainValidationException>()),
      );

      await transferEnvelope.execute(
        periodId: period.id,
        fromEnvelopeId: makanId,
        toEnvelopeId: jajanId,
        amount: 15000,
      );

      final afterRescue = await envelopeRepo.getSummariesByPeriod(period.id);
      expect(afterRescue.firstWhere((e) => e.envelope.id == jajanId).remaining, 0);
      expect(afterRescue.firstWhere((e) => e.envelope.id == makanId).remaining, 1185000);

      // 5. ClosePeriodRolloverUseCase rolls Makan's 1.185.000 surplus into RewardGoal
      final nowUtc = DateTime.utc(2026, 12, 25);
      await goalRepo.saveGoal(
        RewardGoalEntity(
          id: 'goal-konser',
          title: 'Tiket Konser',
          iconKey: 'ic_self_reward',
          targetAmount: 1000000,
          savedAmount: 0,
          isAchieved: false,
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
      );

      final rolledSurplus = await closeRollover.execute(
        periodId: period.id,
        targetType: RolloverTargetType.rewardGoal,
        targetId: 'goal-konser',
        nowUtc: nowUtc,
      );
      expect(rolledSurplus, 1185000);
      expect(await periodRepo.getActivePeriod(), isNull);

      final goalAfter = await goalRepo.getById('goal-konser');
      expect(goalAfter?.savedAmount, 1185000);
      expect(goalAfter?.isAchieved, isTrue);
    });
  });
}
