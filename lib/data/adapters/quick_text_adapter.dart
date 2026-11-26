import '../../core/errors/app_exception.dart';
import '../../domain/contracts/i_input_adapter.dart';
import '../../domain/entities/envelope_entity.dart';
import '../../domain/entities/transaction_draft.dart';
import '../../domain/entities/transaction_entity.dart';
import '../../domain/services/category_resolver.dart';
import '../../domain/services/local_quick_text_parser.dart';

class QuickTextAdapter implements IInputAdapter<String> {
  final CategoryResolver categoryResolver;

  const QuickTextAdapter({required this.categoryResolver});

  @override
  InputSource get source => InputSource.quickText;

  @override
  Future<TransactionDraft> parse(
    String payload,
    List<EnvelopeSummary> userEnvelopes,
  ) async {
    if (userEnvelopes.isEmpty) {
      throw const DomainValidationException('Belum ada pos anggaran aktif.');
    }

    final parsed = LocalQuickTextParser.tryParse(payload);
    if (parsed == null) {
      throw const DomainValidationException(
        'Masukkan nama belanja dan nominal Rupiah yang valid (contoh: kopi 25rb).',
      );
    }

    final resolution = await categoryResolver.resolve(
      rawText: parsed.description,
      activeEnvelopes: userEnvelopes,
    );
    if (resolution == null) {
      throw const DomainValidationException('Gagal mencocokkan pos anggaran.');
    }

    return TransactionDraft(
      merchantName: parsed.description,
      totalAmount: parsed.amount,
      occurredAt: DateTime.now(),
      source: source,
      confidence: resolution.confidence,
      rawNote: payload.trim(),
      items: <DraftSplitItem>[
        DraftSplitItem(
          envelopeId: resolution.envelopeId,
          amount: parsed.amount,
          itemSummary: parsed.description,
          confidence: resolution.confidence,
          matchTier: resolution.tier,
        ),
      ],
    );
  }
}
