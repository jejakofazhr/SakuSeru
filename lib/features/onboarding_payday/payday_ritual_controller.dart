import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/errors/app_exception.dart';
import '../../core/providers/clock_provider.dart';
import '../../core/providers/domain_providers.dart';
import '../../core/utils/merchant_normalizer.dart';
import '../../core/utils/payday_date_utils.dart';
import '../../domain/entities/envelope_entity.dart';
import '../../domain/entities/envelope_preset.dart';
import '../../domain/services/budget_calculator.dart';
import '../../domain/usecases/allocate_payday_usecase.dart';

class RitualEnvelope {
  final String name;
  final EnvelopeType type;
  final String iconKey;
  final String colorToken;
  final bool includeInSafeToSpend;
  final AllocationBucket bucket;
  final int allocated;

  const RitualEnvelope({
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorToken,
    required this.includeInSafeToSpend,
    required this.bucket,
    this.allocated = 0,
  });

  factory RitualEnvelope.fromPreset(EnvelopePreset preset) {
    return RitualEnvelope(
      name: preset.name,
      type: preset.type,
      iconKey: preset.iconKey,
      colorToken: preset.colorToken,
      includeInSafeToSpend: preset.includeInSafeToSpend,
      bucket: preset.bucket,
    );
  }

  RitualEnvelope copyWith({
    String? name,
    EnvelopeType? type,
    String? iconKey,
    String? colorToken,
    bool? includeInSafeToSpend,
    AllocationBucket? bucket,
    int? allocated,
  }) {
    return RitualEnvelope(
      name: name ?? this.name,
      type: type ?? this.type,
      iconKey: iconKey ?? this.iconKey,
      colorToken: colorToken ?? this.colorToken,
      includeInSafeToSpend: includeInSafeToSpend ?? this.includeInSafeToSpend,
      bucket: bucket ?? this.bucket,
      allocated: allocated ?? this.allocated,
    );
  }
}

class PaydayRitualState {
  final int step;
  final String displayName;
  final int income;
  final int paydayDay;
  final List<RitualEnvelope> envelopes;
  final String? errorMessage;
  final bool isSubmitting;

  const PaydayRitualState({
    required this.step,
    required this.displayName,
    required this.income,
    required this.paydayDay,
    required this.envelopes,
    this.errorMessage,
    this.isSubmitting = false,
  });

  int get unallocated => BudgetCalculator.unallocatedAmount(
        totalIncome: income,
        allocations: envelopes.map((e) => e.allocated),
      );

  int sliderMaxFor(int index) {
    final others = <int>[
      for (int i = 0; i < envelopes.length; i++)
        if (i != index) envelopes[i].allocated,
    ];
    return BudgetCalculator.unallocatedAmount(
      totalIncome: income,
      allocations: others,
    ).clamp(0, income);
  }

  bool get canProceed => switch (step) {
        0 => income > 0,
        1 => envelopes.isNotEmpty,
        _ => envelopes.isNotEmpty && income > 0 && unallocated == 0,
      };

  PaydayRitualState copyWith({
    int? step,
    String? displayName,
    int? income,
    int? paydayDay,
    List<RitualEnvelope>? envelopes,
    String? errorMessage,
    bool clearError = false,
    bool? isSubmitting,
  }) {
    return PaydayRitualState(
      step: step ?? this.step,
      displayName: displayName ?? this.displayName,
      income: income ?? this.income,
      paydayDay: paydayDay ?? this.paydayDay,
      envelopes: envelopes ?? this.envelopes,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      isSubmitting: isSubmitting ?? this.isSubmitting,
    );
  }
}

class PaydayRitualController extends Notifier<PaydayRitualState> {
  static const int sliderStep = 10000;

  @override
  PaydayRitualState build() {
    return PaydayRitualState(
      step: 0,
      displayName: '',
      income: 0,
      paydayDay: 25,
      envelopes: EnvelopePresets.defaults
          .map(RitualEnvelope.fromPreset)
          .toList(),
    );
  }

  int get unallocated => state.unallocated;

  bool get canProceed => state.canProceed;

  void setDisplayName(String value) {
    state = state.copyWith(displayName: value, clearError: true);
  }

  void setIncome(int value) {
    final clamped = value < 0 ? 0 : value;
    final remaining = BudgetCalculator.unallocatedAmount(
      totalIncome: clamped,
      allocations: state.envelopes.map((e) => e.allocated),
    );
    final adjustedEnvelopes = remaining < 0
        ? state.envelopes.map((e) => e.copyWith(allocated: 0)).toList()
        : state.envelopes;
    state = state.copyWith(
      income: clamped,
      envelopes: adjustedEnvelopes,
      clearError: true,
    );
  }

  void setPaydayDay(int day) {
    state = state.copyWith(paydayDay: day.clamp(1, 31), clearError: true);
  }

  void togglePreset(String name) {
    final targetNorm = MerchantNormalizer.normalize(name);
    final existingIdx = state.envelopes.indexWhere(
      (e) => MerchantNormalizer.normalize(e.name) == targetNorm,
    );
    if (existingIdx >= 0) {
      final updated = List<RitualEnvelope>.of(state.envelopes)
        ..removeAt(existingIdx);
      state = state.copyWith(envelopes: updated, clearError: true);
      return;
    }

    for (final preset in EnvelopePresets.defaults) {
      if (MerchantNormalizer.normalize(preset.name) == targetNorm) {
        final updated = <RitualEnvelope>[
          ...state.envelopes,
          RitualEnvelope.fromPreset(preset),
        ];
        state = state.copyWith(envelopes: updated, clearError: true);
        return;
      }
    }
  }

  void addCustomEnvelope({
    required String name,
    required String iconKey,
    required String colorToken,
  }) {
    final trimmed = name.trim();
    final normalized = MerchantNormalizer.normalize(trimmed);
    if (trimmed.isEmpty || normalized.isEmpty) {
      state = state.copyWith(errorMessage: 'Nama pos anggaran tidak boleh kosong.');
      return;
    }

    final isDuplicate = state.envelopes.any(
      (e) => MerchantNormalizer.normalize(e.name) == normalized,
    );
    if (isDuplicate) {
      state = state.copyWith(errorMessage: 'Nama pos anggaran sudah ada.');
      return;
    }

    final updated = <RitualEnvelope>[
      ...state.envelopes,
      RitualEnvelope(
        name: trimmed,
        type: EnvelopeType.expense,
        iconKey: iconKey,
        colorToken: colorToken,
        includeInSafeToSpend: true,
        bucket: AllocationBucket.wants,
      ),
    ];
    state = state.copyWith(envelopes: updated, clearError: true);
  }

  void removeEnvelope(String name) {
    final targetNorm = MerchantNormalizer.normalize(name);
    final updated = state.envelopes
        .where((e) => MerchantNormalizer.normalize(e.name) != targetNorm)
        .toList();
    state = state.copyWith(envelopes: updated, clearError: true);
  }

  void setAllocation(int index, int amount) {
    if (index < 0 || index >= state.envelopes.length) return;

    final otherAllocations = <int>[
      for (int i = 0; i < state.envelopes.length; i++)
        if (i != index) state.envelopes[i].allocated,
    ];
    final headroom = BudgetCalculator.unallocatedAmount(
      totalIncome: state.income,
      allocations: otherAllocations,
    ).clamp(0, state.income);

    int resolved = amount.clamp(0, headroom);
    if (resolved > 0 && (headroom - resolved) < sliderStep) {
      resolved = headroom;
    }

    final updated = List<RitualEnvelope>.of(state.envelopes);
    updated[index] = updated[index].copyWith(allocated: resolved);
    state = state.copyWith(envelopes: updated, clearError: true);
  }

  void applyTemplate() {
    if (state.envelopes.isEmpty || state.income <= 0) return;

    final shares = BudgetCalculator.allocateByBucketWeights(
      totalIncome: state.income,
      envelopeBuckets: state.envelopes.map((e) => e.bucket).toList(),
    );
    final updated = <RitualEnvelope>[
      for (int i = 0; i < state.envelopes.length; i++)
        state.envelopes[i].copyWith(allocated: shares[i]),
    ];
    state = state.copyWith(envelopes: updated, clearError: true);
  }

  void next() {
    if (!state.canProceed || state.step >= 2) return;
    state = state.copyWith(step: state.step + 1, clearError: true);
  }

  void back() {
    if (state.step <= 0) return;
    state = state.copyWith(step: state.step - 1, clearError: true);
  }

  Future<bool> submit() async {
    if (state.isSubmitting) return false;
    state = state.copyWith(isSubmitting: true, clearError: true);

    try {
      final referenceDate = ref.read(clockProvider)();
      final bounds = PaydayDateUtils.currentCycleBounds(
        referenceDate: referenceDate,
        paydayDay: state.paydayDay,
      );
      final label = PaydayDateUtils.periodLabel(bounds.endDate);

      await ref.read(allocatePaydayUseCaseProvider).execute(
            AllocatePaydayInput(
              displayName: state.displayName,
              totalIncome: state.income,
              paydayDay: state.paydayDay,
              referenceDate: referenceDate,
              periodLabel: label,
              envelopes: <EnvelopeAllocationDraft>[
                for (final env in state.envelopes)
                  EnvelopeAllocationDraft(
                    name: env.name,
                    type: env.type,
                    iconKey: env.iconKey,
                    colorToken: env.colorToken,
                    allocatedAmount: env.allocated,
                    includeInSafeToSpend: env.includeInSafeToSpend,
                  ),
              ],
            ),
          );

      try {
        await HapticFeedback.mediumImpact();
      } catch (_) {}

      state = state.copyWith(isSubmitting: false);
      return true;
    } on DomainValidationException catch (e) {
      state = state.copyWith(isSubmitting: false, errorMessage: e.message);
      return false;
    } catch (_) {
      state = state.copyWith(
        isSubmitting: false,
        errorMessage: 'Gagal menyimpan anggaran periode baru.',
      );
      return false;
    }
  }
}

final paydayRitualControllerProvider =
    NotifierProvider.autoDispose<PaydayRitualController, PaydayRitualState>(
  PaydayRitualController.new,
);
