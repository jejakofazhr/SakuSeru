import 'package:uuid/uuid.dart';

import '../../core/errors/app_exception.dart';
import '../../core/utils/merchant_normalizer.dart';
import '../../core/utils/payday_date_utils.dart';
import '../contracts/i_period_repository.dart';
import '../contracts/i_settings_repository.dart';
import '../entities/budget_period_entity.dart';
import '../entities/envelope_entity.dart';

class EnvelopeAllocationDraft {
  final String name;
  final EnvelopeType type;
  final String iconKey;
  final String colorToken;
  final int allocatedAmount;
  final bool includeInSafeToSpend;

  const EnvelopeAllocationDraft({
    required this.name,
    required this.type,
    required this.iconKey,
    required this.colorToken,
    required this.allocatedAmount,
    required this.includeInSafeToSpend,
  });
}

class AllocatePaydayInput {
  final String? displayName;
  final int totalIncome;
  final int paydayDay;
  final DateTime referenceDate;
  final String periodLabel;
  final List<EnvelopeAllocationDraft> envelopes;

  const AllocatePaydayInput({
    this.displayName,
    required this.totalIncome,
    required this.paydayDay,
    required this.referenceDate,
    required this.periodLabel,
    required this.envelopes,
  });
}

class AllocatePaydayUseCase {
  final IPeriodRepository periodRepository;
  final ISettingsRepository settingsRepository;
  static const Uuid _uuid = Uuid();

  const AllocatePaydayUseCase({
    required this.periodRepository,
    required this.settingsRepository,
  });

  Future<BudgetPeriodEntity> execute(AllocatePaydayInput input) async {
    if (input.totalIncome <= 0) {
      throw const DomainValidationException('Nominal pemasukan harus lebih dari Rp 0.');
    }
    if (input.paydayDay < 1 || input.paydayDay > 31) {
      throw const DomainValidationException('Tanggal gajian harus antara 1 sampai 31.');
    }
    if (input.envelopes.isEmpty) {
      throw const DomainValidationException('Pilih minimal satu pos anggaran.');
    }

    int allocatedSum = 0;
    final seenNormalizedNames = <String>{};
    for (final draft in input.envelopes) {
      if (draft.name.trim().isEmpty) {
        throw const DomainValidationException('Nama pos anggaran tidak boleh kosong.');
      }
      final normalizedName = MerchantNormalizer.normalize(draft.name);
      if (normalizedName.isEmpty || !seenNormalizedNames.add(normalizedName)) {
        throw const DomainValidationException(
          'Nama pos anggaran tidak boleh duplikat.',
        );
      }
      if (draft.allocatedAmount < 0) {
        throw const DomainValidationException('Alokasi pos tidak boleh bernilai negatif.');
      }
      allocatedSum += draft.allocatedAmount;
    }

    if (allocatedSum > input.totalIncome) {
      throw const DomainValidationException(
        'Total alokasi pos melebihi pemasukan periode ini.',
      );
    }

    final existingActive = await periodRepository.getActivePeriod();
    if (existingActive != null) {
      throw const DomainValidationException(
        'Masih ada periode anggaran aktif. Tutup periode sebelumnya terlebih dahulu.',
      );
    }

    final nowUtc = DateTime.now().toUtc();
    final bounds = PaydayDateUtils.currentCycleBounds(
      referenceDate: input.referenceDate,
      paydayDay: input.paydayDay,
    );

    final periodId = _uuid.v4();
    final period = BudgetPeriodEntity(
      id: periodId,
      label: input.periodLabel.trim().isEmpty
          ? PaydayDateUtils.toIsoDate(bounds.startDate)
          : input.periodLabel.trim(),
      startDate: PaydayDateUtils.toIsoDate(bounds.startDate),
      endDate: PaydayDateUtils.toIsoDate(bounds.endDate),
      totalIncome: input.totalIncome,
      isClosed: false,
      createdAt: nowUtc,
      updatedAt: nowUtc,
    );

    final envelopeEntities = <EnvelopeEntity>[
      for (int i = 0; i < input.envelopes.length; i++)
        EnvelopeEntity(
          id: _uuid.v4(),
          periodId: periodId,
          name: input.envelopes[i].name.trim(),
          envelopeType: input.envelopes[i].type,
          iconKey: input.envelopes[i].iconKey,
          colorToken: input.envelopes[i].colorToken,
          allocatedAmount: input.envelopes[i].allocatedAmount,
          rolloverInAmount: 0,
          includeInSafeToSpend: input.envelopes[i].includeInSafeToSpend,
          sortOrder: i,
          createdAt: nowUtc,
          updatedAt: nowUtc,
        ),
    ];

    final currentSettings = await settingsRepository.getSettings();
    final trimmedName = input.displayName?.trim();
    final updatedSettings = currentSettings.copyWith(
      displayName:
          (trimmedName != null && trimmedName.isNotEmpty) ? trimmedName : null,
      defaultPaydayDay: input.paydayDay,
      defaultMonthlyIncome: input.totalIncome,
      updatedAt: nowUtc,
    );

    await periodRepository.createPeriodWithEnvelopesAtomic(
      period: period,
      envelopes: envelopeEntities,
      updatedSettings: updatedSettings,
    );

    return period;
  }
}
