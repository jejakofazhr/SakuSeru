import '../../core/errors/app_exception.dart';
import '../../domain/contracts/i_input_adapter.dart';
import '../../domain/entities/envelope_entity.dart';
import '../../domain/entities/transaction_draft.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/services/category_resolver.dart';

class ManualEntryPayload {
  final int amount;
  final String merchantName;
  final String? selectedEnvelopeId;
  final DateTime? occurredAt;
  final String? paymentMethod;
  final String? note;
  final List<DraftSplitItem>? splits;

  const ManualEntryPayload({
    required this.amount,
    this.merchantName = '',
    this.selectedEnvelopeId,
    this.occurredAt,
    this.paymentMethod,
    this.note,
    this.splits,
  });
}

class ManualFormAdapter implements IInputAdapter<ManualEntryPayload> {
  final CategoryResolver categoryResolver;

  const ManualFormAdapter({required this.categoryResolver});

  @override
  InputSource get source => InputSource.manual;

  @override
  Future<TransactionDraft> parse(
    ManualEntryPayload payload,
    List<EnvelopeSummary> userEnvelopes,
  ) async {
    if (payload.amount <= 0) {
      throw const DomainValidationException('Nominal transaksi harus lebih dari Rp 0.');
    }
    if (userEnvelopes.isEmpty) {
      throw const DomainValidationException('Belum ada pos anggaran aktif.');
    }

    final resolvedMerchant = payload.merchantName.trim().isEmpty
        ? 'Catatan Manual'
        : payload.merchantName.trim();

    if (payload.splits != null && payload.splits!.isNotEmpty) {
      final activeEnvelopeIds = userEnvelopes.map((e) => e.envelope.id).toSet();
      if (payload.splits!.any((s) => !activeEnvelopeIds.contains(s.envelopeId))) {
        throw const DomainValidationException(
          'Pos anggaran pada rincian split tidak aktif.',
        );
      }
      final sum = payload.splits!.fold<int>(0, (acc, s) => acc + s.amount);
      if (sum != payload.amount || payload.splits!.any((s) => s.amount <= 0)) {
        throw const DomainValidationException(
          'Total rincian pos harus sama dengan nominal transaksi.',
        );
      }
      return TransactionDraft(
        merchantName: resolvedMerchant,
        totalAmount: payload.amount,
        occurredAt: payload.occurredAt ?? DateTime.now(),
        source: source,
        items: payload.splits!,
        confidence: 1.0,
        paymentMethod: payload.paymentMethod,
        rawNote: payload.note,
      );
    }

    if (payload.selectedEnvelopeId != null) {
      final exists = userEnvelopes.any(
        (e) => e.envelope.id == payload.selectedEnvelopeId,
      );
      if (!exists) {
        throw const DomainValidationException('Pos anggaran yang dipilih tidak aktif.');
      }
      return TransactionDraft(
        merchantName: resolvedMerchant,
        totalAmount: payload.amount,
        occurredAt: payload.occurredAt ?? DateTime.now(),
        source: source,
        confidence: 1.0,
        paymentMethod: payload.paymentMethod,
        rawNote: payload.note,
        items: <DraftSplitItem>[
          DraftSplitItem(
            envelopeId: payload.selectedEnvelopeId!,
            amount: payload.amount,
            itemSummary: resolvedMerchant,
            confidence: 1.0,
            matchTier: CategoryMatchTier.userMemory,
          ),
        ],
      );
    }

    final resolution = await categoryResolver.resolve(
      rawText: resolvedMerchant,
      activeEnvelopes: userEnvelopes,
    );
    if (resolution == null) {
      throw const DomainValidationException('Gagal mencocokkan pos anggaran.');
    }

    return TransactionDraft(
      merchantName: resolvedMerchant,
      totalAmount: payload.amount,
      occurredAt: payload.occurredAt ?? DateTime.now(),
      source: source,
      confidence: resolution.confidence,
      paymentMethod: payload.paymentMethod,
      rawNote: payload.note,
      items: <DraftSplitItem>[
        DraftSplitItem(
          envelopeId: resolution.envelopeId,
          amount: payload.amount,
          itemSummary: resolvedMerchant,
          confidence: resolution.confidence,
          matchTier: resolution.tier,
        ),
      ],
    );
  }
}
