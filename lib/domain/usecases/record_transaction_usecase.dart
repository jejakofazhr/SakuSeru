import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/merchant_normalizer.dart';
import '../contracts/i_envelope_repository.dart';
import '../contracts/i_merchant_rule_repository.dart';
import '../contracts/i_period_repository.dart';
import '../contracts/i_settings_repository.dart';
import '../contracts/i_transaction_repository.dart';
import '../entities/envelope_entity.dart';
import '../entities/transaction_draft.dart';
import '../entities/transaction_entity.dart';
import '../services/streak_engine.dart';

/// THE single entry point for recording, undoing, and restoring transactions
/// (`docs/architecture.md` §4.D, `docs/coding-rules.md` §1.1).
class RecordTransactionUseCase {
  final ITransactionRepository transactionRepository;
  final IPeriodRepository periodRepository;
  final IEnvelopeRepository envelopeRepository;
  final IMerchantRuleRepository merchantRuleRepository;
  final ISettingsRepository settingsRepository;
  static const Uuid _uuid = Uuid();

  const RecordTransactionUseCase({
    required this.transactionRepository,
    required this.periodRepository,
    required this.envelopeRepository,
    required this.merchantRuleRepository,
    required this.settingsRepository,
  });

  Future<String> execute(ConfirmedTransactionInput input) async {
    if (input.txType == TransactionType.envelopeTransfer) {
      throw const DomainValidationException(
        'Gunakan fitur pindah saldo antar pos untuk transfer amplop.',
      );
    }

    if (input.totalAmount <= 0 || input.splits.isEmpty) {
      throw const LedgerIntegrityException(
        'Nominal transaksi dan rincian pos wajib lebih dari Rp 0.',
      );
    }

    int splitSum = 0;
    for (final split in input.splits) {
      if (split.amount <= 0) {
        throw const LedgerIntegrityException(
          'Setiap rincian pos wajib memiliki nominal lebih dari Rp 0.',
        );
      }
      splitSum += split.amount;
    }

    if (splitSum != input.totalAmount) {
      throw const LedgerIntegrityException(
        'Total rincian pos harus sama dengan total transaksi.',
      );
    }

    final period = await periodRepository.getById(input.periodId);
    if (period == null || period.isClosed) {
      throw const DomainValidationException(
        'Periode anggaran tidak aktif atau sudah ditutup.',
      );
    }

    final periodEnvelopes = await envelopeRepository.getByPeriod(input.periodId);
    final envelopeById = <String, EnvelopeEntity>{
      for (final env in periodEnvelopes) env.id: env,
    };

    for (final split in input.splits) {
      if (!envelopeById.containsKey(split.envelopeId)) {
        throw const LedgerIntegrityException(
          'Pos tujuan tidak ditemukan pada periode anggaran aktif.',
        );
      }
    }

    final nowUtc = DateTime.now().toUtc();
    final txId = _uuid.v4();
    final merchant = input.merchantName.trim().isEmpty
        ? 'Transaksi'
        : input.merchantName.trim();

    final txEntity = TransactionEntity(
      id: txId,
      periodId: input.periodId,
      txType: input.txType,
      merchantName: merchant,
      totalAmount: input.totalAmount,
      paymentMethod: input.paymentMethod,
      inputSource: input.source,
      ocrConfidence: input.ocrConfidence,
      note: input.note,
      occurredAt: input.occurredAt.toUtc(),
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

    final splitEntities = <TransactionSplitEntity>[
      for (final s in input.splits)
        TransactionSplitEntity(
          id: _uuid.v4(),
          transactionId: txId,
          envelopeId: s.envelopeId,
          amount: s.amount,
          itemSummary: s.itemSummary,
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
    ];

    await transactionRepository.saveTransactionAtomic(txEntity, splitEntities);

    if (input.txType == TransactionType.expense &&
        input.didUserConfirmCategory &&
        input.merchantName.trim().isNotEmpty &&
        input.splits.length == 1) {
      final normalized = MerchantNormalizer.normalize(input.merchantName);
      final chosenEnvelope = envelopeById[input.splits.single.envelopeId];
      if (normalized.isNotEmpty && chosenEnvelope != null) {
        await merchantRuleRepository.learnRule(
          normalizedMerchant: normalized,
          preferredEnvelopeName: chosenEnvelope.name,
          nowUtc: nowUtc,
        );
      }
    }

    final currentSettings = await settingsRepository.getSettings();
    final updatedSettings = StreakEngine.registerActivity(
      current: currentSettings,
      activityLocalTime: input.occurredAt.toLocal(),
      updatedAtUtc: nowUtc,
    );
    await settingsRepository.saveSettings(updatedSettings);

    return txId;
  }

  Future<void> undoTransaction(String transactionId, {DateTime? nowUtc}) async {
    final tx = await transactionRepository
        .getTransactionHeaderByIdIncludingDeleted(transactionId);
    if (tx == null) {
      throw const DomainValidationException('Transaksi tidak ditemukan.');
    }
    if (tx.txType == TransactionType.envelopeTransfer) {
      throw const DomainValidationException(
        'Transaksi transfer antar pos tidak dapat dibatalkan lewat Undo biasa.',
      );
    }
    final period = await periodRepository.getById(tx.periodId);
    if (period == null || period.isClosed) {
      throw const DomainValidationException(
        'Periode anggaran sudah ditutup, transaksi tidak dapat diubah.',
      );
    }
    await transactionRepository.softDeleteTransaction(
      transactionId,
      (nowUtc ?? DateTime.now()).toUtc(),
    );
  }

  Future<void> restoreTransaction(String transactionId, {DateTime? nowUtc}) async {
    final tx = await transactionRepository
        .getTransactionHeaderByIdIncludingDeleted(transactionId);
    if (tx == null) {
      throw const DomainValidationException('Transaksi tidak ditemukan.');
    }
    if (tx.txType == TransactionType.envelopeTransfer) {
      throw const DomainValidationException(
        'Transaksi transfer antar pos tidak dapat dipulihkan lewat Restore biasa.',
      );
    }
    final period = await periodRepository.getById(tx.periodId);
    if (period == null || period.isClosed) {
      throw const DomainValidationException(
        'Periode anggaran sudah ditutup, transaksi tidak dapat diubah.',
      );
    }
    await transactionRepository.restoreTransaction(
      transactionId,
      (nowUtc ?? DateTime.now()).toUtc(),
    );
  }
}
