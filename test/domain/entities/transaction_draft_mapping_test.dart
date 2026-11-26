import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/errors/app_exception.dart';
import 'package:sakuseru/domain/entities/transaction_draft.dart';
import 'package:sakuseru/domain/entities/transaction_entity.dart';

void main() {
  TransactionDraft draftOf({
    required InputSource source,
    List<DraftSplitItem>? items,
    double confidence = 0.9,
  }) {
    return TransactionDraft(
      merchantName: 'Kopi Kenangan',
      totalAmount: 28000,
      occurredAt: DateTime.utc(2026, 11, 26, 7, 20),
      source: source,
      confidence: confidence,
      rawNote: 'kopi kenangan 28rb',
      items: items ??
          const <DraftSplitItem>[
            DraftSplitItem(
              envelopeId: 'env-jajan',
              amount: 28000,
              itemSummary: 'Kopi Kenangan',
              confidence: 0.85,
              matchTier: CategoryMatchTier.localDictionary,
            ),
          ],
    );
  }

  group('TransactionDraft.withEdits', () {
    test('rewrites total, merchant, envelope, and tier of a single-split draft', () {
      final edited = draftOf(source: InputSource.quickText).withEdits(
        totalAmount: 30000,
        merchantName: 'Warteg',
        envelopeId: 'env-b',
        matchTier: CategoryMatchTier.userMemory,
      );
      expect(edited.totalAmount, 30000);
      expect(edited.merchantName, 'Warteg');
      expect(edited.source, InputSource.quickText);
      expect(edited.items.single.envelopeId, 'env-b');
      expect(edited.items.single.amount, 30000);
      expect(edited.items.single.matchTier, CategoryMatchTier.userMemory);
    });

    test('throws DomainValidationException when the draft has several splits', () {
      final multi = draftOf(
        source: InputSource.scanReceipt,
        items: const <DraftSplitItem>[
          DraftSplitItem(
            envelopeId: 'a',
            amount: 10000,
            confidence: 0.9,
            matchTier: CategoryMatchTier.fallback,
          ),
          DraftSplitItem(
            envelopeId: 'b',
            amount: 18000,
            confidence: 0.9,
            matchTier: CategoryMatchTier.fallback,
          ),
        ],
      );
      expect(() => multi.withEdits(totalAmount: 20000), throwsA(isA<DomainValidationException>()));
    });
  });

  group('ConfirmedTransactionInput.fromDraft', () {
    test('maps splits one-to-one and keeps OCR confidence only for scan sources', () {
      final scan = ConfirmedTransactionInput.fromDraft(
        draft: draftOf(
          source: InputSource.scanReceipt,
          items: const <DraftSplitItem>[
            DraftSplitItem(
              envelopeId: 'a',
              amount: 10000,
              itemSummary: 'Roti',
              confidence: 0.9,
              matchTier: CategoryMatchTier.fallback,
            ),
            DraftSplitItem(
              envelopeId: 'b',
              amount: 18000,
              confidence: 0.9,
              matchTier: CategoryMatchTier.fallback,
            ),
          ],
        ),
        periodId: 'p1',
        didUserConfirmCategory: false,
      );
      expect(scan.splits.length, 2);
      expect(scan.splits.first.envelopeId, 'a');
      expect(scan.splits.first.itemSummary, 'Roti');
      expect(scan.splits.last.amount, 18000);
      expect(scan.ocrConfidence, 0.9);
      expect(scan.periodId, 'p1');
      expect(scan.didUserConfirmCategory, isFalse);
      expect(scan.note, 'kopi kenangan 28rb');

      final quick = ConfirmedTransactionInput.fromDraft(
        draft: draftOf(source: InputSource.quickText),
        periodId: 'p1',
        didUserConfirmCategory: true,
      );
      expect(quick.ocrConfidence, isNull);
      expect(quick.source, InputSource.quickText);
      expect(quick.totalAmount, 28000);
      expect(quick.didUserConfirmCategory, isTrue);
    });
  });
}
