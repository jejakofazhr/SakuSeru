import 'dart:convert';

import '../../core/utils/merchant_normalizer.dart';
import '../contracts/i_merchant_rule_repository.dart';
import '../entities/envelope_entity.dart';
import '../entities/transaction_draft.dart';

class CategoryTagEntry {
  final String tag;
  final List<String> envelopeAliases;
  final List<String> keywords;

  const CategoryTagEntry({
    required this.tag,
    required this.envelopeAliases,
    required this.keywords,
  });
}

class MerchantDictionary {
  final int version;
  final List<CategoryTagEntry> entries;

  const MerchantDictionary({
    required this.version,
    required this.entries,
  });

  factory MerchantDictionary.fromJsonString(String rawJson) {
    final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
    final version = (decoded['version'] as num?)?.toInt() ?? 1;
    final rawTags =
        (decoded['category_tags'] as Map<String, dynamic>?) ?? const <String, dynamic>{};

    final entries = <CategoryTagEntry>[];
    for (final entry in rawTags.entries) {
      final map = entry.value as Map<String, dynamic>;
      final aliases = ((map['envelope_aliases'] as List<dynamic>?) ?? const <dynamic>[])
          .map((e) => MerchantNormalizer.normalize(e.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
      final keywords = ((map['keywords'] as List<dynamic>?) ?? const <dynamic>[])
          .map((e) => MerchantNormalizer.normalize(e.toString()))
          .where((e) => e.isNotEmpty)
          .toList();
      entries.add(
        CategoryTagEntry(
          tag: entry.key,
          envelopeAliases: aliases,
          keywords: keywords,
        ),
      );
    }
    return MerchantDictionary(version: version, entries: entries);
  }
}

class CategoryResolution {
  final String envelopeId;
  final double confidence;
  final CategoryMatchTier tier;

  const CategoryResolution({
    required this.envelopeId,
    required this.confidence,
    required this.tier,
  });
}

/// 3-Tier offline category resolver (`docs/ocr-pipeline.md` §4):
/// 1. User Memory (`merchant_category_rules`, `0.98`)
/// 2. Bundled Indonesian Merchant Dictionary (`id_merchant_dict.json`, `0.85`)
/// 3. Active Custom Envelope Name (`0.80`) / Flexible Fallback (`0.50`)
class CategoryResolver {
  final IMerchantRuleRepository ruleRepository;
  final MerchantDictionary dictionary;

  const CategoryResolver({
    required this.ruleRepository,
    required this.dictionary,
  });

  Future<CategoryResolution?> resolve({
    required String rawText,
    required List<EnvelopeSummary> activeEnvelopes,
  }) async {
    if (activeEnvelopes.isEmpty) return null;

    final normalized = MerchantNormalizer.normalize(rawText);

    if (normalized.isNotEmpty) {
      // Tier 1: Learned User Memory (exact first, then longest whole-phrase substring)
      final tier1Envelope = await _resolveFromUserMemory(normalized, activeEnvelopes);
      if (tier1Envelope != null) {
        return CategoryResolution(
          envelopeId: tier1Envelope.envelope.id,
          confidence: 0.98,
          tier: CategoryMatchTier.userMemory,
        );
      }

      // Tier 2: Bundled Indonesian Merchant Dictionary (longest keyword match wins)
      final tier2Envelope = _resolveFromDictionary(normalized, activeEnvelopes);
      if (tier2Envelope != null) {
        return CategoryResolution(
          envelopeId: tier2Envelope.envelope.id,
          confidence: 0.85,
          tier: CategoryMatchTier.localDictionary,
        );
      }

      // Tier 3a: Direct match against user's custom envelope names
      final tier3Named = _resolveFromEnvelopeNames(normalized, activeEnvelopes);
      if (tier3Named != null) {
        return CategoryResolution(
          envelopeId: tier3Named.envelope.id,
          confidence: 0.80,
          tier: CategoryMatchTier.envelopeName,
        );
      }
    }

    // Tier 3b: Safe fallback to first flexible envelope
    final fallbackEnvelope = activeEnvelopes.firstWhere(
      (e) => e.envelope.includeInSafeToSpend,
      orElse: () => activeEnvelopes.first,
    );
    return CategoryResolution(
      envelopeId: fallbackEnvelope.envelope.id,
      confidence: 0.50,
      tier: CategoryMatchTier.fallback,
    );
  }

  Future<EnvelopeSummary?> _resolveFromUserMemory(
    String normalized,
    List<EnvelopeSummary> activeEnvelopes,
  ) async {
    final exactRule = await ruleRepository.findByNormalizedMerchant(normalized);
    if (exactRule != null) {
      final matched = _findEnvelopeByExactNormalizedName(
        exactRule.preferredEnvelopeName,
        activeEnvelopes,
      );
      if (matched != null) return matched;
    }

    final allRules = await ruleRepository.getAllRules();
    if (allRules.isEmpty) return null;

    final sortedRules = allRules.toList()
      ..sort(
        (a, b) => b.normalizedMerchant.length.compareTo(a.normalizedMerchant.length),
      );

    for (final rule in sortedRules) {
      if (rule.normalizedMerchant.isEmpty) continue;
      if (_containsPhrase(normalized, rule.normalizedMerchant)) {
        final matched = _findEnvelopeByExactNormalizedName(
          rule.preferredEnvelopeName,
          activeEnvelopes,
        );
        if (matched != null) return matched;
      }
    }
    return null;
  }

  EnvelopeSummary? _resolveFromDictionary(
    String normalized,
    List<EnvelopeSummary> activeEnvelopes,
  ) {
    final candidates = <(String keyword, CategoryTagEntry entry)>[];
    for (final entry in dictionary.entries) {
      for (final kw in entry.keywords) {
        candidates.add((kw, entry));
      }
    }
    candidates.sort((a, b) => b.$1.length.compareTo(a.$1.length));

    final tokens = normalized.split(' ');
    for (final (keyword, entry) in candidates) {
      final matched = _containsPhrase(normalized, keyword) ||
          (keyword.length >= 5 && tokens.any((t) => t.startsWith(keyword)));
      if (!matched) continue;

      final mapped = _mapTagEntryToEnvelope(entry, activeEnvelopes);
      if (mapped != null) return mapped;
    }
    return null;
  }

  EnvelopeSummary? _mapTagEntryToEnvelope(
    CategoryTagEntry entry,
    List<EnvelopeSummary> activeEnvelopes,
  ) {
    for (final alias in entry.envelopeAliases) {
      for (final env in activeEnvelopes) {
        final envNorm = MerchantNormalizer.normalize(env.envelope.name);
        if (envNorm == alias || _containsPhrase(envNorm, alias)) {
          return env;
        }
      }
    }

    final expectedType = switch (entry.tag) {
      'self_reward' => EnvelopeType.selfReward,
      'savings' => EnvelopeType.savings,
      'bills_utilities' => EnvelopeType.fixedBill,
      _ => null,
    };
    if (expectedType != null) {
      for (final env in activeEnvelopes) {
        if (env.envelope.envelopeType == expectedType) return env;
      }
    }
    return null;
  }

  EnvelopeSummary? _resolveFromEnvelopeNames(
    String normalized,
    List<EnvelopeSummary> activeEnvelopes,
  ) {
    final sorted = activeEnvelopes.toList()
      ..sort((a, b) => b.envelope.name.length.compareTo(a.envelope.name.length));

    for (final env in sorted) {
      final envNorm = MerchantNormalizer.normalize(env.envelope.name);
      if (envNorm.length < 3) continue;
      if (_containsPhrase(normalized, envNorm)) {
        return env;
      }
    }
    return null;
  }

  EnvelopeSummary? _findEnvelopeByExactNormalizedName(
    String preferredName,
    List<EnvelopeSummary> activeEnvelopes,
  ) {
    final targetNorm = MerchantNormalizer.normalize(preferredName);
    if (targetNorm.isEmpty) return null;
    for (final env in activeEnvelopes) {
      if (MerchantNormalizer.normalize(env.envelope.name) == targetNorm) {
        return env;
      }
    }
    return null;
  }

  static bool _containsPhrase(String normalizedHaystack, String normalizedNeedle) {
    return ' $normalizedHaystack '.contains(' $normalizedNeedle ');
  }
}
