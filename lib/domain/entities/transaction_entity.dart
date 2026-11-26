enum TransactionType {
  expense('expense'),
  income('income'),
  envelopeTransfer('envelope_transfer');

  final String storageValue;

  const TransactionType(this.storageValue);

  static TransactionType fromStorage(String raw) {
    for (final value in TransactionType.values) {
      if (value.storageValue == raw) return value;
    }
    return TransactionType.expense;
  }
}

enum InputSource {
  scanReceipt('scan_receipt'),
  qrisScreenshot('qris_screenshot'),
  quickText('quick_text'),
  manual('manual');

  final String storageValue;

  const InputSource(this.storageValue);

  static InputSource fromStorage(String raw) {
    for (final value in InputSource.values) {
      if (value.storageValue == raw) return value;
    }
    return InputSource.manual;
  }
}

class TransactionEntity {
  final String id;
  final String periodId;
  final TransactionType txType;
  final String merchantName;
  final int totalAmount;
  final String? paymentMethod;
  final InputSource inputSource;
  final double? ocrConfidence;
  final String? note;
  final DateTime occurredAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const TransactionEntity({
    required this.id,
    required this.periodId,
    required this.txType,
    required this.merchantName,
    required this.totalAmount,
    this.paymentMethod,
    required this.inputSource,
    this.ocrConfidence,
    this.note,
    required this.occurredAt,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });

  TransactionEntity copyWith({
    String? merchantName,
    int? totalAmount,
    String? paymentMethod,
    String? note,
    DateTime? occurredAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool clearDeletedAt = false,
  }) {
    return TransactionEntity(
      id: id,
      periodId: periodId,
      txType: txType,
      merchantName: merchantName ?? this.merchantName,
      totalAmount: totalAmount ?? this.totalAmount,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      inputSource: inputSource,
      ocrConfidence: ocrConfidence,
      note: note ?? this.note,
      occurredAt: occurredAt ?? this.occurredAt,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: clearDeletedAt ? null : (deletedAt ?? this.deletedAt),
    );
  }
}

class TransactionSplitEntity {
  final String id;
  final String transactionId;
  final String envelopeId;
  final int amount;
  final String? itemSummary;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;

  const TransactionSplitEntity({
    required this.id,
    required this.transactionId,
    required this.envelopeId,
    required this.amount,
    this.itemSummary,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
  });
}

class TransactionWithSplits {
  final TransactionEntity transaction;
  final List<TransactionSplitEntity> splits;

  const TransactionWithSplits({
    required this.transaction,
    required this.splits,
  });

  int amountForEnvelope(String envelopeId) {
    int sum = 0;
    for (final s in splits) {
      if (s.envelopeId == envelopeId) {
        sum += s.amount;
      }
    }
    return sum > 0 ? sum : transaction.totalAmount;
  }
}
