import '../../core/errors/app_exception.dart';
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

  /// Returns a copy of this single-split draft with the confirmation-sheet edits applied.
  TransactionDraft withEdits({
    int? totalAmount,
    String? merchantName,
    String? envelopeId,
    CategoryMatchTier? matchTier,
  }) {
    if (items.length != 1) {
      throw const DomainValidationException(
        'Hanya transaksi dengan satu pos yang bisa diedit di sini.',
      );
    }
    final item = items.single;
    final newAmount = totalAmount ?? this.totalAmount;
    return TransactionDraft(
      merchantName: merchantName ?? this.merchantName,
      totalAmount: newAmount,
      occurredAt: occurredAt,
      source: source,
      confidence: confidence,
      paymentMethod: paymentMethod,
      rawNote: rawNote,
      items: <DraftSplitItem>[
        DraftSplitItem(
          envelopeId: envelopeId ?? item.envelopeId,
          amount: newAmount,
          itemSummary: item.itemSummary,
          confidence: item.confidence,
          matchTier: matchTier ?? item.matchTier,
        ),
      ],
    );
  }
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

  /// The single draft-to-input mapping shared by every input door.
  factory ConfirmedTransactionInput.fromDraft({
    required TransactionDraft draft,
    required String periodId,
    required bool didUserConfirmCategory,
  }) {
    final isOcrSource = draft.source == InputSource.scanReceipt ||
        draft.source == InputSource.qrisScreenshot;
    return ConfirmedTransactionInput(
      periodId: periodId,
      merchantName: draft.merchantName,
      totalAmount: draft.totalAmount,
      source: draft.source,
      occurredAt: draft.occurredAt,
      paymentMethod: draft.paymentMethod,
      ocrConfidence: isOcrSource ? draft.confidence : null,
      note: draft.rawNote,
      didUserConfirmCategory: didUserConfirmCategory,
      splits: <ConfirmedSplitInput>[
        for (final item in draft.items)
          ConfirmedSplitInput(
            envelopeId: item.envelopeId,
            amount: item.amount,
            itemSummary: item.itemSummary,
          ),
      ],
    );
  }
}
