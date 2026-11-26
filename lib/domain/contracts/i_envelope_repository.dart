import '../entities/envelope_entity.dart';
import '../entities/transaction_entity.dart';

abstract interface class IEnvelopeRepository {
  Future<List<EnvelopeEntity>> getByPeriod(String periodId);

  Future<List<EnvelopeSummary>> getSummariesByPeriod(String periodId);

  Stream<List<EnvelopeSummary>> watchSummariesByPeriod(String periodId);

  Future<EnvelopeEntity?> getById(String id);

  Future<void> saveEnvelope(EnvelopeEntity envelope);

  Future<void> softDeleteEnvelope(String envelopeId, DateTime deletedAtUtc);

  Future<void> transferRolloverAtomic({
    required String fromEnvelopeId,
    required String toEnvelopeId,
    required int amount,
    required TransactionEntity auditTransaction,
    required TransactionSplitEntity auditSplit,
  });
}
