import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/errors/app_exception.dart';
import 'package:sakuseru/domain/contracts/i_backup_service.dart';
import 'package:sakuseru/domain/contracts/i_envelope_repository.dart';
import 'package:sakuseru/domain/contracts/i_input_adapter.dart';
import 'package:sakuseru/domain/contracts/i_merchant_rule_repository.dart';
import 'package:sakuseru/domain/contracts/i_period_repository.dart';
import 'package:sakuseru/domain/contracts/i_receipt_extractor.dart';
import 'package:sakuseru/domain/contracts/i_reward_goal_repository.dart';
import 'package:sakuseru/domain/contracts/i_settings_repository.dart';
import 'package:sakuseru/domain/contracts/i_transaction_repository.dart';
import 'package:sakuseru/domain/entities/app_settings_entity.dart';
import 'package:sakuseru/domain/entities/budget_period_entity.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/merchant_rule_entity.dart';
import 'package:sakuseru/domain/entities/receipt_extraction.dart';
import 'package:sakuseru/domain/entities/reward_goal_entity.dart';
import 'package:sakuseru/domain/entities/transaction_draft.dart';
import 'package:sakuseru/domain/entities/transaction_entity.dart';
import 'package:sakuseru/domain/services/budget_calculator.dart';

void main() {
  group('Domain Enums & Entities', () {
    test('EnvelopeType, TransactionType, and InputSource round-trip SQLite storage strings', () {
      for (final type in EnvelopeType.values) {
        expect(EnvelopeType.fromStorage(type.storageValue), type);
      }
      expect(EnvelopeType.fromStorage('unknown_type'), EnvelopeType.expense);

      for (final txType in TransactionType.values) {
        expect(TransactionType.fromStorage(txType.storageValue), txType);
      }
      expect(TransactionType.fromStorage('unknown_tx'), TransactionType.expense);

      for (final source in InputSource.values) {
        expect(InputSource.fromStorage(source.storageValue), source);
      }
      expect(InputSource.fromStorage('unknown_src'), InputSource.manual);
    });

    test('EnvelopeSummary delegates remaining, ratio, and health to BudgetCalculator', () {
      final now = DateTime.utc(2026, 11, 26);
      final envelope = EnvelopeEntity(
        id: 'env-jajan',
        periodId: 'period-1',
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
      );

      final summary = EnvelopeSummary(envelope: envelope, totalSpent: 320000);
      expect(summary.remaining, 80000);
      expect(summary.remainingRatio, closeTo(0.20, 0.0001));
      expect(summary.health, EnvelopeHealth.warning);
      expect(summary.toBalanceSnapshot().remaining, 80000);
      expect(summary.toBalanceSnapshot().includeInSafeToSpend, isTrue);
    });

    test('DomainValidationException is an AppException and entities support copyWith', () {
      const AppException err = DomainValidationException('Alokasi tidak valid');
      expect(err.message, 'Alokasi tidak valid');
      expect(err, isA<DomainValidationException>());

      final now = DateTime.utc(2026, 11, 26);
      final settings = AppSettingsEntity.initial(now);
      final updated = settings.copyWith(currentStreak: 5, longestStreak: 5);
      expect(updated.currentStreak, 5);
      expect(updated.displayName, 'Sobat Saku');

      // Verify all contract types and entity types are reachable
      expect(IInputAdapter, isNotNull);
      expect(IReceiptExtractor, isNotNull);
      expect(IImagePreprocessor, isNotNull);
      expect(ISettingsRepository, isNotNull);
      expect(IPeriodRepository, isNotNull);
      expect(IEnvelopeRepository, isNotNull);
      expect(ITransactionRepository, isNotNull);
      expect(IMerchantRuleRepository, isNotNull);
      expect(IRewardGoalRepository, isNotNull);
      expect(IBackupService, isNotNull);
      expect(BudgetPeriodEntity, isNotNull);
      expect(MerchantRuleEntity, isNotNull);
      expect(RewardGoalEntity, isNotNull);
      expect(TransactionDraft, isNotNull);
      expect(TransactionWithSplits, isNotNull);
      expect(RawReceiptExtraction, isNotNull);
    });
  });
}
