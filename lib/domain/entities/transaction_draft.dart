import 'transaction_entity.dart';

enum CategoryMatchTier {
  userMemory,
  localDictionary,
  envelopeName,
  fallback,
}

class DraftSplitItem {
  final String envelopeId;
  final int amount;
  final String? itemSummary;
  final double confidence;
  final CategoryMatchTier matchTier;

  const DraftSplitItem({
    required this.envelopeId,
    required this.amount,
    this.itemSummary,
    required this.confidence,
    required this.matchTier,
  });
}

class TransactionDraft {
  final String merchantName;
  final int totalAmount;
  final DateTime occurredAt;
  final InputSource source;
  final List<DraftSplitItem> items;
  final double confidence;
  final String? paymentMethod;
  final String? rawNote;

  const TransactionDraft({
    required this.merchantName,
    required this.totalAmount,
    required this.occurredAt,
    required this.source,
    required this.items,
    required this.confidence,
    this.paymentMethod,
    this.rawNote,
  });
}

class ConfirmedSplitInput {
  final String envelopeId;
  final int amount;
  final String? itemSummary;

  const ConfirmedSplitInput({
    required this.envelopeId,
    required this.amount,
    this.itemSummary,
  });
}

class ConfirmedTransactionInput {
  final String periodId;
  final TransactionType txType;
  final String merchantName;
  final int totalAmount;
  final List<ConfirmedSplitInput> splits;
  final InputSource source;
  final DateTime occurredAt;
  final String? paymentMethod;
  final double? ocrConfidence;
  final String? note;
  final bool didUserConfirmCategory;

  const ConfirmedTransactionInput({
    required this.periodId,
    this.txType = TransactionType.expense,
    required this.merchantName,
    required this.totalAmount,
    required this.splits,
    required this.source,
    required this.occurredAt,
    this.paymentMethod,
    this.ocrConfidence,
    this.note,
    this.didUserConfirmCategory = true,
  });
}
