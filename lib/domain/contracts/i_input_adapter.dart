import '../entities/envelope_entity.dart';
import '../entities/transaction_draft.dart';
import '../entities/transaction_entity.dart';

abstract interface class IInputAdapter<TPayload> {
  InputSource get source;

  Future<TransactionDraft> parse(
    TPayload payload,
    List<EnvelopeSummary> userEnvelopes,
  );
}
