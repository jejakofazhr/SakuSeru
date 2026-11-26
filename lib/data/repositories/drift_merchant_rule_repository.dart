import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../domain/contracts/i_merchant_rule_repository.dart';
import '../../domain/entities/merchant_rule_entity.dart';
import '../local/app_database.dart';
import 'drift_mappers.dart';

class DriftMerchantRuleRepository implements IMerchantRuleRepository {
  final AppDatabase _db;
  static const Uuid _uuid = Uuid();

  const DriftMerchantRuleRepository(this._db);

  @override
  Future<MerchantRuleEntity?> findByNormalizedMerchant(
    String normalizedMerchant,
  ) async {
    final row = await (_db.select(_db.merchantCategoryRulesTable)
          ..where((t) => t.normalizedMerchant.equals(normalizedMerchant)))
        .getSingleOrNull();
    return row == null ? null : DriftMappers.merchantRuleFromRow(row);
  }

  @override
  Future<List<MerchantRuleEntity>> getAllRules() async {
    final rows = await (_db.select(_db.merchantCategoryRulesTable)
          ..orderBy(<OrderingTerm Function($MerchantCategoryRulesTableTable)>[
            (t) => OrderingTerm.desc(t.matchCount),
            (t) => OrderingTerm.desc(t.updatedAt),
          ]))
        .get();
    return rows.map(DriftMappers.merchantRuleFromRow).toList();
  }

  @override
  Stream<List<MerchantRuleEntity>> watchAllRules() {
    return (_db.select(_db.merchantCategoryRulesTable)
          ..orderBy(<OrderingTerm Function($MerchantCategoryRulesTableTable)>[
            (t) => OrderingTerm.desc(t.matchCount),
            (t) => OrderingTerm.desc(t.updatedAt),
          ]))
        .watch()
        .map((rows) => rows.map(DriftMappers.merchantRuleFromRow).toList());
  }

  @override
  Future<void> learnRule({
    required String normalizedMerchant,
    required String preferredEnvelopeName,
    required DateTime nowUtc,
  }) async {
    if (normalizedMerchant.trim().isEmpty) return;
    final nowMs = DriftMappers.toEpochMs(nowUtc);

    await _db.transaction(() async {
      final existing = await (_db.select(_db.merchantCategoryRulesTable)
            ..where((t) => t.normalizedMerchant.equals(normalizedMerchant)))
          .getSingleOrNull();

      if (existing != null) {
        await (_db.update(_db.merchantCategoryRulesTable)
              ..where((t) => t.id.equals(existing.id)))
            .write(
          MerchantCategoryRulesTableCompanion(
            preferredEnvelopeName: Value<String>(preferredEnvelopeName),
            matchCount: Value<int>(existing.matchCount + 1),
            updatedAt: Value<int>(nowMs),
          ),
        );
      } else {
        await _db.into(_db.merchantCategoryRulesTable).insert(
              MerchantCategoryRulesTableCompanion.insert(
                id: _uuid.v4(),
                normalizedMerchant: normalizedMerchant,
                preferredEnvelopeName: preferredEnvelopeName,
                matchCount: const Value<int>(1),
                updatedAt: nowMs,
              ),
            );
      }
    });
  }

  @override
  Future<void> deleteRule(String id) async {
    await (_db.delete(_db.merchantCategoryRulesTable)
          ..where((t) => t.id.equals(id)))
        .go();
  }
}
