import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../contracts/i_envelope_repository.dart';
import '../contracts/i_period_repository.dart';
import '../entities/envelope_entity.dart';
import '../entities/transaction_entity.dart';

class TransferEnvelopeUseCase {
  final IPeriodRepository periodRepository;
  final IEnvelopeRepository envelopeRepository;
  static const Uuid _uuid = Uuid();

  const TransferEnvelopeUseCase({
    required this.periodRepository,
    required this.envelopeRepository,
  });

  Future<void> execute({
    required String periodId,
    required String fromEnvelopeId,
    required String toEnvelopeId,
    required int amount,
    String? note,
    DateTime? nowUtc,
  }) async {
    if (fromEnvelopeId == toEnvelopeId) {
      throw const DomainValidationException(
        'Pos sumber dan pos tujuan tidak boleh sama.',
      );
    }
    if (amount <= 0) {
      throw const DomainValidationException(
        'Nominal pemindahan saldo harus lebih dari Rp 0.',
      );
    }

    final period = await periodRepository.getById(periodId);
    if (period == null || period.isClosed) {
      throw const DomainValidationException(
        'Periode anggaran tidak aktif atau sudah ditutup.',
      );
    }

    final summaries = await envelopeRepository.getSummariesByPeriod(periodId);
    EnvelopeSummary? fromSummary;
    EnvelopeSummary? toSummary;
    for (final s in summaries) {
      if (s.envelope.id == fromEnvelopeId) fromSummary = s;
      if (s.envelope.id == toEnvelopeId) toSummary = s;
    }

    if (fromSummary == null || toSummary == null) {
      throw const DomainValidationException(
        'Pos sumber atau tujuan tidak aktif pada periode ini.',
      );
    }

    if (fromSummary.remaining < amount) {
      throw DomainValidationException(
        'Sisa saldo Pos ${fromSummary.envelope.name} tidak mencukupi untuk dipinjam.',
      );
    }

    final ts = (nowUtc ?? DateTime.now()).toUtc();
    final txId = _uuid.v4();
    final label =
        'Pinjam dari ${fromSummary.envelope.name} ke ${toSummary.envelope.name}';

    final auditTransaction = TransactionEntity(
      id: txId,
      periodId: periodId,
      txType: TransactionType.envelopeTransfer,
      merchantName: label,
      totalAmount: amount,
      inputSource: InputSource.manual,
      note: note,
      occurredAt: ts,
      createdAt: ts,
      updatedAt: ts,
    );

    final auditSplit = TransactionSplitEntity(
      id: _uuid.v4(),
      transactionId: txId,
      envelopeId: toEnvelopeId,
      amount: amount,
      itemSummary: label,
      createdAt: ts,
      updatedAt: ts,
    );

    await envelopeRepository.transferRolloverAtomic(
      fromEnvelopeId: fromEnvelopeId,
      toEnvelopeId: toEnvelopeId,
      amount: amount,
      auditTransaction: auditTransaction,
      auditSplit: auditSplit,
    );
  }
}
