class MerchantRuleEntity {
  final String id;
  final String normalizedMerchant;
  final String preferredEnvelopeName;
  final int matchCount;
  final DateTime updatedAt;

  const MerchantRuleEntity({
    required this.id,
    required this.normalizedMerchant,
    required this.preferredEnvelopeName,
    required this.matchCount,
    required this.updatedAt,
  });
}
