import '../entities/merchant_rule_entity.dart';

abstract interface class IMerchantRuleRepository {
  Future<MerchantRuleEntity?> findByNormalizedMerchant(
    String normalizedMerchant,
  );

  Future<List<MerchantRuleEntity>> getAllRules();

  Stream<List<MerchantRuleEntity>> watchAllRules();

  Future<void> learnRule({
    required String normalizedMerchant,
    required String preferredEnvelopeName,
    required DateTime nowUtc,
  });

  Future<void> deleteRule(String id);
}
