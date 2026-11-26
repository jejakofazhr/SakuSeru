import 'package:drift/drift.dart';

import '../../core/errors/app_exception.dart';
import '../../domain/contracts/i_envelope_repository.dart';
import '../../domain/entities/envelope_entity.dart';
import '../../domain/entities/transaction_entity.dart';
import '../local/app_database.dart';
import 'drift_mappers.dart';

class DriftEnvelopeRepository implements IEnvelopeRepository {
  final AppDatabase _db;

  const DriftEnvelopeRepository(this._db);

  static const String _summariesSql = '''
    SELECT e.id,
           e.period_id,
           e.name,
           e.envelope_type,
           e.icon_key,
           e.color_token,
           e.allocated_amount,
           e.rollover_in_amount,
           e.include_in_safe_to_spend,
           e.sort_order,
           e.created_at,
           e.updated_at,
           e.deleted_at,
           COALESCE((
             SELECT SUM(s.amount)
             FROM transaction_splits s
             INNER JOIN transactions t ON t.id = s.transaction_id
             WHERE s.envelope_id = e.id
               AND s.deleted_at IS NULL
               AND t.deleted_at IS NULL
               AND t.tx_type = 'expense'
           ), 0) AS total_spent
    FROM envelopes e
    WHERE e.period_id = ?
      AND e.deleted_at IS NULL
    ORDER BY e.sort_order ASC, e.created_at ASC
  ''';

  Selectable<EnvelopeSummary> _summariesQuery(String periodId) {
    return _db
        .customSelect(
          _summariesSql,
          variables: <Variable<Object>>[Variable.withString(periodId)],
          readsFrom: <ResultSetImplementation<dynamic, dynamic>>{
            _db.envelopesTable,
            _db.transactionsTable,
            _db.transactionSplitsTable,
          },
        )
        .map((row) {
      final entity = EnvelopeEntity(
        id: row.read<String>('id'),
        periodId: row.read<String>('period_id'),
        name: row.read<String>('name'),
        envelopeType: EnvelopeType.fromStorage(row.read<String>('envelope_type')),
        iconKey: row.read<String>('icon_key'),
        colorToken: row.read<String>('color_token'),
        allocatedAmount: row.read<int>('allocated_amount'),
        rolloverInAmount: row.read<int>('rollover_in_amount'),
        includeInSafeToSpend: row.read<int>('include_in_safe_to_spend') != 0,
        sortOrder: row.read<int>('sort_order'),
        createdAt: DriftMappers.fromEpochMs(row.read<int>('created_at')),
        updatedAt: DriftMappers.fromEpochMs(row.read<int>('updated_at')),
        deletedAt: DriftMappers.fromNullableEpochMs(row.readNullable<int>('deleted_at')),
      );
      return EnvelopeSummary(
        envelope: entity,
        totalSpent: row.read<int>('total_spent'),
      );
    });
  }

  @override
  Future<List<EnvelopeEntity>> getByPeriod(String periodId) async {
    final rows = await (_db.select(_db.envelopesTable)
          ..where((t) => t.periodId.equals(periodId) & t.deletedAt.isNull())
          ..orderBy(<OrderingTerm Function($EnvelopesTableTable)>[
            (t) => OrderingTerm.asc(t.sortOrder),
            (t) => OrderingTerm.asc(t.createdAt),
          ]))
        .get();
    return rows.map(DriftMappers.envelopeFromRow).toList();
  }

  @override
  Future<List<EnvelopeSummary>> getSummariesByPeriod(String periodId) {
    return _summariesQuery(periodId).get();
  }

  @override
  Stream<List<EnvelopeSummary>> watchSummariesByPeriod(String periodId) {
    return _summariesQuery(periodId).watch();
  }

  @override
  Future<EnvelopeEntity?> getById(String id) async {
    final row = await (_db.select(_db.envelopesTable)
          ..where((t) => t.id.equals(id) & t.deletedAt.isNull()))
        .getSingleOrNull();
    return row == null ? null : DriftMappers.envelopeFromRow(row);
  }

  @override
  Future<void> saveEnvelope(EnvelopeEntity envelope) async {
    await _db
        .into(_db.envelopesTable)
        .insertOnConflictUpdate(DriftMappers.envelopeToCompanion(envelope));
  }

  @override
  Future<void> softDeleteEnvelope(String envelopeId, DateTime deletedAtUtc) async {
    final ms = DriftMappers.toEpochMs(deletedAtUtc);
    await (_db.update(_db.envelopesTable)
          ..where((t) => t.id.equals(envelopeId)))
        .write(
      EnvelopesTableCompanion(
        deletedAt: Value<int?>(ms),
        updatedAt: Value<int>(ms),
      ),
    );
  }

  @override
  Future<void> transferRolloverAtomic({
    required String fromEnvelopeId,
    required String toEnvelopeId,
    required int amount,
    required TransactionEntity auditTransaction,
    required TransactionSplitEntity auditSplit,
  }) async {
    await _db.transaction(() async {
      final fromRow = await (_db.select(_db.envelopesTable)
            ..where((t) => t.id.equals(fromEnvelopeId) & t.deletedAt.isNull()))
          .getSingleOrNull();
      final toRow = await (_db.select(_db.envelopesTable)
            ..where((t) => t.id.equals(toEnvelopeId) & t.deletedAt.isNull()))
          .getSingleOrNull();

      if (fromRow == null || toRow == null) {
        throw const DomainValidationException('Pos asal atau tujuan tidak ditemukan.');
      }
      if (fromRow.periodId != toRow.periodId ||
          fromRow.periodId != auditTransaction.periodId) {
        throw const DomainValidationException(
          'Pos asal dan tujuan harus berada pada periode anggaran yang sama.',
        );
      }

      final periodRow = await (_db.select(_db.budgetPeriodsTable)
            ..where(
              (p) =>
                  p.id.equals(auditTransaction.periodId) & p.deletedAt.isNull(),
            ))
          .getSingleOrNull();
      if (periodRow == null || periodRow.isClosed != 0) {
        throw const DomainValidationException(
          'Periode anggaran tidak aktif atau sudah ditutup.',
        );
      }

      final spentRow = await _db.customSelect(
        '''
        SELECT COALESCE(SUM(s.amount), 0) AS total_spent
        FROM transaction_splits s
        INNER JOIN transactions t ON t.id = s.transaction_id
        WHERE s.envelope_id = ?
          AND s.deleted_at IS NULL
          AND t.deleted_at IS NULL
          AND t.tx_type = 'expense'
        ''',
        variables: <Variable<Object>>[Variable.withString(fromEnvelopeId)],
      ).getSingle();
      final fromSpent = spentRow.read<int>('total_spent');
      final fromRemaining =
          fromRow.allocatedAmount + fromRow.rolloverInAmount - fromSpent;
      if (fromRemaining < amount) {
        throw DomainValidationException(
          'Sisa saldo Pos ${fromRow.name} tidak mencukupi untuk dipinjam.',
        );
      }

      final updatedMs = DriftMappers.toEpochMs(auditTransaction.updatedAt);

      await (_db.update(_db.envelopesTable)
            ..where((t) => t.id.equals(fromEnvelopeId)))
          .write(
        EnvelopesTableCompanion(
          rolloverInAmount: Value<int>(fromRow.rolloverInAmount - amount),
          updatedAt: Value<int>(updatedMs),
        ),
      );

      await (_db.update(_db.envelopesTable)
            ..where((t) => t.id.equals(toEnvelopeId)))
          .write(
        EnvelopesTableCompanion(
          rolloverInAmount: Value<int>(toRow.rolloverInAmount + amount),
          updatedAt: Value<int>(updatedMs),
        ),
      );

      await _db.into(_db.transactionsTable).insert(
            DriftMappers.transactionToCompanion(auditTransaction),
          );
      await _db.into(_db.transactionSplitsTable).insert(
            DriftMappers.splitToCompanion(auditSplit),
          );
    });
  }
}
