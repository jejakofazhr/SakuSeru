import 'package:drift/drift.dart';

import '../../domain/contracts/i_transaction_repository.dart';
import '../../domain/entities/transaction_entity.dart';
import '../local/app_database.dart';
import 'drift_mappers.dart';

class DriftTransactionRepository implements ITransactionRepository {
  final AppDatabase _db;

  const DriftTransactionRepository(this._db);

  @override
  Future<void> saveTransactionAtomic(
    TransactionEntity tx,
    List<TransactionSplitEntity> splits,
  ) async {
    await _db.transaction(() async {
      await _db
          .into(_db.transactionsTable)
          .insert(DriftMappers.transactionToCompanion(tx));

      for (final split in splits) {
        await _db
            .into(_db.transactionSplitsTable)
            .insert(DriftMappers.splitToCompanion(split));
      }
    });
  }

  @override
  Future<void> softDeleteTransaction(
    String transactionId,
    DateTime deletedAtUtc,
  ) async {
    final ms = DriftMappers.toEpochMs(deletedAtUtc);
    await _db.transaction(() async {
      await (_db.update(_db.transactionsTable)
            ..where((t) => t.id.equals(transactionId)))
          .write(
        TransactionsTableCompanion(
          deletedAt: Value<int?>(ms),
          updatedAt: Value<int>(ms),
        ),
      );
      await (_db.update(_db.transactionSplitsTable)
            ..where((s) => s.transactionId.equals(transactionId)))
          .write(
        TransactionSplitsTableCompanion(
          deletedAt: Value<int?>(ms),
          updatedAt: Value<int>(ms),
        ),
      );
    });
  }

  @override
  Future<void> restoreTransaction(
    String transactionId,
    DateTime updatedAtUtc,
  ) async {
    final ms = DriftMappers.toEpochMs(updatedAtUtc);
    await _db.transaction(() async {
      await (_db.update(_db.transactionsTable)
            ..where((t) => t.id.equals(transactionId)))
          .write(
        TransactionsTableCompanion(
          deletedAt: const Value<int?>(null),
          updatedAt: Value<int>(ms),
        ),
      );
      await (_db.update(_db.transactionSplitsTable)
            ..where((s) => s.transactionId.equals(transactionId)))
          .write(
        TransactionSplitsTableCompanion(
          deletedAt: const Value<int?>(null),
          updatedAt: Value<int>(ms),
        ),
      );
    });
  }

  @override
  Future<TransactionWithSplits?> getById(String transactionId) async {
    final txRow = await (_db.select(_db.transactionsTable)
          ..where((t) => t.id.equals(transactionId) & t.deletedAt.isNull()))
        .getSingleOrNull();
    if (txRow == null) return null;

    final splitRows = await (_db.select(_db.transactionSplitsTable)
          ..where(
            (s) => s.transactionId.equals(transactionId) & s.deletedAt.isNull(),
          )
          ..orderBy(<OrderingTerm Function($TransactionSplitsTableTable)>[
            (s) => OrderingTerm.asc(s.createdAt),
          ]))
        .get();

    return TransactionWithSplits(
      transaction: DriftMappers.transactionFromRow(txRow),
      splits: splitRows.map(DriftMappers.splitFromRow).toList(),
    );
  }

  @override
  Future<TransactionEntity?> getTransactionHeaderByIdIncludingDeleted(
    String transactionId,
  ) async {
    final txRow = await (_db.select(_db.transactionsTable)
          ..where((t) => t.id.equals(transactionId)))
        .getSingleOrNull();
    return txRow == null ? null : DriftMappers.transactionFromRow(txRow);
  }

  @override
  Stream<List<TransactionWithSplits>> watchByPeriod(String periodId) {
    final trigger = _db.customSelect(
      'SELECT 1',
      readsFrom: <ResultSetImplementation<dynamic, dynamic>>{
        _db.transactionsTable,
        _db.transactionSplitsTable,
      },
    ).watch();

    return trigger.asyncMap((_) async {
      final txRows = await (_db.select(_db.transactionsTable)
            ..where(
              (t) => t.periodId.equals(periodId) & t.deletedAt.isNull(),
            )
            ..orderBy(<OrderingTerm Function($TransactionsTableTable)>[
              (t) => OrderingTerm.desc(t.occurredAt),
              (t) => OrderingTerm.desc(t.createdAt),
            ]))
          .get();

      return _attachActiveSplits(txRows);
    });
  }

  @override
  Stream<List<TransactionWithSplits>> watchByEnvelope(String envelopeId) {
    final trigger = _db.customSelect(
      'SELECT 1',
      readsFrom: <ResultSetImplementation<dynamic, dynamic>>{
        _db.transactionsTable,
        _db.transactionSplitsTable,
      },
    ).watch();

    return trigger.asyncMap((_) async {
      final matchingSplits = await (_db.select(_db.transactionSplitsTable)
            ..where(
              (s) => s.envelopeId.equals(envelopeId) & s.deletedAt.isNull(),
            ))
          .get();
      if (matchingSplits.isEmpty) return const <TransactionWithSplits>[];

      final txIds = matchingSplits.map((s) => s.transactionId).toSet().toList();
      final txRows = await (_db.select(_db.transactionsTable)
            ..where((t) => t.id.isIn(txIds) & t.deletedAt.isNull())
            ..orderBy(<OrderingTerm Function($TransactionsTableTable)>[
              (t) => OrderingTerm.desc(t.occurredAt),
              (t) => OrderingTerm.desc(t.createdAt),
            ]))
          .get();

      return _attachActiveSplits(txRows);
    });
  }

  Future<List<TransactionWithSplits>> _attachActiveSplits(
    List<TransactionsTableData> txRows,
  ) async {
    if (txRows.isEmpty) return const <TransactionWithSplits>[];
    final txIds = txRows.map((t) => t.id).toList();
    final splitRows = await (_db.select(_db.transactionSplitsTable)
          ..where((s) => s.transactionId.isIn(txIds) & s.deletedAt.isNull())
          ..orderBy(<OrderingTerm Function($TransactionSplitsTableTable)>[
            (s) => OrderingTerm.asc(s.createdAt),
          ]))
        .get();

    final splitsByTx = <String, List<TransactionSplitEntity>>{};
    for (final s in splitRows) {
      (splitsByTx[s.transactionId] ??= <TransactionSplitEntity>[])
          .add(DriftMappers.splitFromRow(s));
    }

    return txRows
        .map(
          (t) => TransactionWithSplits(
            transaction: DriftMappers.transactionFromRow(t),
            splits: splitsByTx[t.id] ?? const <TransactionSplitEntity>[],
          ),
        )
        .toList();
  }
}
