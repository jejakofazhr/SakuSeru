import '../entities/transaction_entity.dart';

abstract interface class ITransactionRepository {
  Future<void> saveTransactionAtomic(
    TransactionEntity tx,
    List<TransactionSplitEntity> splits,
  );

  Future<void> softDeleteTransaction(
    String transactionId,
    DateTime deletedAtUtc,
  );

  Future<void> restoreTransaction(
    String transactionId,
    DateTime updatedAtUtc,
  );

  Future<TransactionWithSplits?> getById(String transactionId);

  Future<TransactionEntity?> getTransactionHeaderByIdIncludingDeleted(
    String transactionId,
  );

  Stream<List<TransactionWithSplits>> watchByPeriod(String periodId);

  Stream<List<TransactionWithSplits>> watchByEnvelope(String envelopeId);
}
