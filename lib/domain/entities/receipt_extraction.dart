class ExtractedLineItem {
  final String name;
  final int amount;

  const ExtractedLineItem({
    required this.name,
    required this.amount,
  });
}

class RawReceiptExtraction {
  final String merchantName;
  final int totalAmount;
  final DateTime? occurredAt;
  final String? paymentMethod;
  final List<ExtractedLineItem> lineItems;
  final double confidence;
  final String rawText;

  const RawReceiptExtraction({
    required this.merchantName,
    required this.totalAmount,
    this.occurredAt,
    this.paymentMethod,
    this.lineItems = const <ExtractedLineItem>[],
    required this.confidence,
    required this.rawText,
  });
}

class RestoreSummary {
  final int schemaVersion;
  final int periodsCount;
  final int envelopesCount;
  final int transactionsCount;
  final int merchantRulesCount;
  final int rewardGoalsCount;

  const RestoreSummary({
    required this.schemaVersion,
    required this.periodsCount,
    required this.envelopesCount,
    required this.transactionsCount,
    required this.merchantRulesCount,
    required this.rewardGoalsCount,
  });
}
