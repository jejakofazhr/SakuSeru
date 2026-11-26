import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/domain/contracts/i_merchant_rule_repository.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/merchant_rule_entity.dart';
import 'package:sakuseru/domain/entities/transaction_draft.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';

class _InMemoryMerchantRuleRepo implements IMerchantRuleRepository {
  final Map<String, MerchantRuleEntity> _rules = <String, MerchantRuleEntity>{};

  @override
  Future<MerchantRuleEntity?> findByNormalizedMerchant(String normalizedMerchant) async =>
      _rules[normalizedMerchant];

  @override
  Future<List<MerchantRuleEntity>> getAllRules() async => _rules.values.toList();

  @override
  Stream<List<MerchantRuleEntity>> watchAllRules() => Stream.value(_rules.values.toList());

  @override
  Future<void> learnRule({
    required String normalizedMerchant,
    required String preferredEnvelopeName,
    required DateTime nowUtc,
  }) async {
    final existing = _rules[normalizedMerchant];
    _rules[normalizedMerchant] = MerchantRuleEntity(
      id: existing?.id ?? 'rule-${_rules.length + 1}',
      normalizedMerchant: normalizedMerchant,
      preferredEnvelopeName: preferredEnvelopeName,
      matchCount: (existing?.matchCount ?? 0) + 1,
      updatedAt: nowUtc,
    );
  }

  @override
  Future<void> deleteRule(String id) async {
    _rules.removeWhere((_, v) => v.id == id);
  }
}

void main() {
  late MerchantDictionary dictionary;
  late _InMemoryMerchantRuleRepo ruleRepo;
  late CategoryResolver resolver;
  late List<EnvelopeSummary> envelopes;

  EnvelopeSummary makeEnv(
    String id,
    String name, {
    EnvelopeType type = EnvelopeType.expense,
    bool flexible = true,
  }) {
    final now = DateTime.utc(2026, 11, 26);
    return EnvelopeSummary(
      envelope: EnvelopeEntity(
        id: id,
        periodId: 'p1',
        name: name,
        envelopeType: type,
        iconKey: 'ic_makan',
        colorToken: 'financeFood',
        allocatedAmount: 500000,
        rolloverInAmount: 0,
        includeInSafeToSpend: flexible,
        sortOrder: 0,
        createdAt: now,
        updatedAt: now,
      ),
      totalSpent: 0,
    );
  }

  setUp(() {
    final raw = File('assets/data/id_merchant_dict.json').readAsStringSync();
    dictionary = MerchantDictionary.fromJsonString(raw);
    ruleRepo = _InMemoryMerchantRuleRepo();
    resolver = CategoryResolver(ruleRepository: ruleRepo, dictionary: dictionary);
    envelopes = <EnvelopeSummary>[
      makeEnv('env-tabungan', 'Tabungan', type: EnvelopeType.savings, flexible: false),
      makeEnv('env-makan', 'Makan'),
      makeEnv('env-jajan', 'Jajan'),
      makeEnv('env-bensin', 'Bensin'),
      makeEnv('env-tagihan', 'Tagihan', type: EnvelopeType.fixedBill, flexible: false),
      makeEnv('env-kucing', 'Kucing'),
    ];
  });

  group('CategoryResolver 3-Tier Priority', () {
    test('Tier 1 user memory overrides Tier 2 default dictionary and supports branch substrings',
        () async {
      // Before learning: Alfamart maps to food_meals -> Makan (0.85)
      final initial = await resolver.resolve(
        rawText: 'PT. Alfamart T245',
        activeEnvelopes: envelopes,
      );
      expect(initial?.envelopeId, 'env-makan');
      expect(initial?.confidence, 0.85);
      expect(initial?.tier, CategoryMatchTier.localDictionary);

      // User corrects Alfamart -> Jajan
      await ruleRepo.learnRule(
        normalizedMerchant: 'alfamart',
        preferredEnvelopeName: 'Jajan',
        nowUtc: DateTime.utc(2026, 11, 26),
      );

      final learnedExact = await resolver.resolve(
        rawText: 'PT. Alfamart T245',
        activeEnvelopes: envelopes,
      );
      expect(learnedExact?.envelopeId, 'env-jajan');
      expect(learnedExact?.confidence, 0.98);
      expect(learnedExact?.tier, CategoryMatchTier.userMemory);

      final learnedBranch = await resolver.resolve(
        rawText: 'Alfamart Kemang Selatan',
        activeEnvelopes: envelopes,
      );
      expect(learnedBranch?.envelopeId, 'env-jajan');
      expect(learnedBranch?.tier, CategoryMatchTier.userMemory);
    });

    test('falls through from stale Tier 1 rule when envelope was removed in new period',
        () async {
      await ruleRepo.learnRule(
        normalizedMerchant: 'kopi kenangan',
        preferredEnvelopeName: 'Ngopi Kantor',
        nowUtc: DateTime.utc(2026, 10, 10),
      );

      final resolved = await resolver.resolve(
        rawText: 'Kopi Kenangan #0042',
        activeEnvelopes: envelopes,
      );
      expect(resolved?.envelopeId, 'env-jajan');
      expect(resolved?.confidence, 0.85);
      expect(resolved?.tier, CategoryMatchTier.localDictionary);
    });

    test('respects word boundaries on short keywords and resolves Tier 3 custom envelope & fallback',
        () async {
      // "Extra" contains "xl", must NOT match bills_utilities ("xl"), must match "ayam" -> Makan
      final wordBoundary = await resolver.resolve(
        rawText: 'Extra Pedas Ayam Geprek',
        activeEnvelopes: envelopes,
      );
      expect(wordBoundary?.envelopeId, 'env-makan');

      // Tier 3 custom envelope name match ("Kucing")
      final customMatch = await resolver.resolve(
        rawText: 'Pasir Kucing Wangi',
        activeEnvelopes: envelopes,
      );
      expect(customMatch?.envelopeId, 'env-kucing');
      expect(customMatch?.confidence, 0.80);
      expect(customMatch?.tier, CategoryMatchTier.envelopeName);

      // Fallback picks first flexible envelope (env-makan, skipping non-flexible env-tabungan)
      final fallback = await resolver.resolve(
        rawText: 'Toko Serba Ada Misterius',
        activeEnvelopes: envelopes,
      );
      expect(fallback?.envelopeId, 'env-makan');
      expect(fallback?.confidence, 0.50);
      expect(fallback?.tier, CategoryMatchTier.fallback);

      expect(await resolver.resolve(rawText: 'Kopi', activeEnvelopes: const []), isNull);

      // Spaceless PT.Indomaret & J.CO & Jajan&Kopi envelope matching
      final jajanKopiEnvs = <EnvelopeSummary>[
        makeEnv('env-jk', 'Jajan&Kopi'),
        makeEnv('env-makan', 'Makan'),
      ];
      final jco = await resolver.resolve(
        rawText: 'J.CO Donuts & Coffee',
        activeEnvelopes: jajanKopiEnvs,
      );
      expect(jco?.envelopeId, 'env-jk');
      expect(jco?.tier, CategoryMatchTier.localDictionary);

      final ptIndo = await resolver.resolve(
        rawText: 'PT.Indomaret Cabang Utama',
        activeEnvelopes: jajanKopiEnvs,
      );
      expect(ptIndo?.envelopeId, 'env-makan');
      expect(ptIndo?.tier, CategoryMatchTier.localDictionary);
    });
  });
}
