import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/providers/clock_provider.dart';
import '../../core/providers/domain_providers.dart';
import '../../data/adapters/manual_form_adapter.dart';
import '../../domain/entities/budget_period_entity.dart';
import '../../domain/entities/envelope_entity.dart';
import '../../domain/entities/transaction_draft.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionEntryState {
  final InputSource source;
  final int amount;
  final String merchantName;
  final String? envelopeId;
  final String? periodId;
  final CategoryMatchTier? matchTier;
  final double confidence;
  final bool didUserConfirmCategory;
  final bool isSaving;
  final String? errorMessage;
  final TransactionDraft? seedDraft;

  const TransactionEntryState({
    required this.source,
    required this.amount,
    required this.merchantName,
    this.envelopeId,
    this.periodId,
    this.matchTier,
    this.confidence = 1.0,
    this.didUserConfirmCategory = false,
    this.isSaving = false,
    this.errorMessage,
    this.seedDraft,
  });

  TransactionEntryState copyWith({
    InputSource? source,
    int? amount,
    String? merchantName,
    String? envelopeId,
    String? periodId,
    CategoryMatchTier? matchTier,
    double? confidence,
    bool? didUserConfirmCategory,
    bool? isSaving,
    String? errorMessage,
    bool clearError = false,
    TransactionDraft? seedDraft,
  }) {
    return TransactionEntryState(
      source: source ?? this.source,
      amount: amount ?? this.amount,
      merchantName: merchantName ?? this.merchantName,
      envelopeId: envelopeId ?? this.envelopeId,
      periodId: periodId ?? this.periodId,
      matchTier: matchTier ?? this.matchTier,
      confidence: confidence ?? this.confidence,
      didUserConfirmCategory:
          didUserConfirmCategory ?? this.didUserConfirmCategory,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      seedDraft: seedDraft ?? this.seedDraft,
    );
  }
}

class TransactionEntryController extends Notifier<TransactionEntryState> {
  @override
  TransactionEntryState build() {
    return const TransactionEntryState(
      source: InputSource.manual,
      amount: 0,
      merchantName: '',
    );
  }

  Future<void> beginManual() async {
    final syncPeriod = ref.read(activePeriodStreamProvider).value;
    final syncEnvs = ref.read(activeEnvelopesStreamProvider).value;
    final syncFirstEnvId = (syncEnvs != null && syncEnvs.isNotEmpty)
        ? syncEnvs.first.envelope.id
        : null;

    state = TransactionEntryState(
      source: InputSource.manual,
      amount: 0,
      merchantName: '',
      envelopeId: syncFirstEnvId,
      periodId: syncPeriod?.id,
      confidence: 1.0,
      didUserConfirmCategory: false,
    );

    if (syncPeriod == null || syncFirstEnvId == null) {
      final period = syncPeriod ?? await _resolveActivePeriod();
      if (period == null) return;
      final envs =
          syncEnvs ?? await _resolveEnvelopesForPeriod(period.id);
      if (state.source == InputSource.manual) {
        state = state.copyWith(
          periodId: state.periodId ?? period.id,
          envelopeId: state.envelopeId ??
              (envs.isNotEmpty ? envs.first.envelope.id : null),
        );
      }
    }
  }

  void beginFromDraft(TransactionDraft draft) {
    final syncPeriod = ref.read(activePeriodStreamProvider).value;
    final firstItem = draft.items.isNotEmpty ? draft.items.first : null;
    state = TransactionEntryState(
      source: draft.source,
      amount: draft.totalAmount,
      merchantName: draft.merchantName,
      envelopeId: firstItem?.envelopeId,
      periodId: syncPeriod?.id,
      matchTier: firstItem?.matchTier,
      confidence: draft.confidence,
      didUserConfirmCategory: false,
      seedDraft: draft,
    );
  }

  void setAmount(int value) {
    state = state.copyWith(amount: value < 0 ? 0 : value, clearError: true);
  }

  void setMerchant(String value) {
    state = state.copyWith(merchantName: value, clearError: true);
  }

  void selectEnvelope(String id) {
    state = state.copyWith(
      envelopeId: id,
      matchTier: CategoryMatchTier.userMemory,
      didUserConfirmCategory: true,
      clearError: true,
    );
  }

  Future<String?> save() async {
    if (state.isSaving) return null;
    state = state.copyWith(isSaving: true, clearError: true);

    try {
      final targetPeriodId =
          state.periodId ?? (await _resolveActivePeriod())?.id;
      if (targetPeriodId == null) {
        state = state.copyWith(
          isSaving: false,
          errorMessage: 'Periode anggaran tidak aktif atau sudah ditutup.',
        );
        return null;
      }

      final envelopes = await _resolveEnvelopesForPeriod(targetPeriodId);
      final TransactionDraft draft;
      if (state.source == InputSource.manual) {
        draft = await ref.read(manualFormAdapterProvider).parse(
              ManualEntryPayload(
                amount: state.amount,
                merchantName: state.merchantName,
                selectedEnvelopeId: state.envelopeId,
                occurredAt: ref.read(clockProvider)(),
              ),
              envelopes,
            );
      } else {
        final seed = state.seedDraft;
        if (seed == null) {
          state = state.copyWith(
            isSaving: false,
            errorMessage: 'Data transaksi awal tidak ditemukan.',
          );
          return null;
        }
        draft = seed.withEdits(
          totalAmount: state.amount,
          merchantName: state.merchantName,
          envelopeId: state.envelopeId,
          matchTier: state.matchTier,
        );
      }

      final confirmed = ConfirmedTransactionInput.fromDraft(
        draft: draft,
        periodId: targetPeriodId,
        didUserConfirmCategory: state.didUserConfirmCategory,
      );

      final txId =
          await ref.read(recordTransactionUseCaseProvider).execute(confirmed);
      state = state.copyWith(isSaving: false);
      return txId;
    } on AppException catch (e) {
      state = state.copyWith(isSaving: false, errorMessage: e.message);
      return null;
    } catch (_) {
      state = state.copyWith(
        isSaving: false,
        errorMessage: 'Gagal menyimpan transaksi.',
      );
      return null;
    }
  }

  Future<BudgetPeriodEntity?> _resolveActivePeriod() async {
    final streamed = ref.read(activePeriodStreamProvider);
    if (streamed.hasValue) return streamed.value;
    return ref.read(periodRepositoryProvider).getActivePeriod();
  }

  Future<List<EnvelopeSummary>> _resolveEnvelopesForPeriod(
    String periodId,
  ) async {
    final streamed = ref.read(activeEnvelopesStreamProvider);
    if (streamed.hasValue) return streamed.requireValue;
    return ref.read(envelopeRepositoryProvider).getSummariesByPeriod(periodId);
  }
}

final transactionEntryControllerProvider = NotifierProvider.autoDispose<
    TransactionEntryController, TransactionEntryState>(
  TransactionEntryController.new,
);
