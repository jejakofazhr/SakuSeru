import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/adapters/manual_form_adapter.dart';
import '../../data/adapters/quick_text_adapter.dart';
import '../../data/local/app_database.dart';
import '../../data/repositories/drift_envelope_repository.dart';
import '../../data/repositories/drift_merchant_rule_repository.dart';
import '../../data/repositories/drift_period_repository.dart';
import '../../data/repositories/drift_reward_goal_repository.dart';
import '../../data/repositories/drift_settings_repository.dart';
import '../../data/repositories/drift_transaction_repository.dart';
import '../../domain/contracts/i_envelope_repository.dart';
import '../../domain/contracts/i_merchant_rule_repository.dart';
import '../../domain/contracts/i_period_repository.dart';
import '../../domain/contracts/i_reward_goal_repository.dart';
import '../../domain/contracts/i_settings_repository.dart';
import '../../domain/contracts/i_transaction_repository.dart';
import '../../domain/entities/app_settings_entity.dart';
import '../../domain/entities/budget_period_entity.dart';
import '../../domain/entities/envelope_entity.dart';
import '../../domain/services/category_resolver.dart';
import '../../domain/usecases/allocate_payday_usecase.dart';
import '../../domain/usecases/close_period_rollover_usecase.dart';
import '../../domain/usecases/record_transaction_usecase.dart';
import '../../domain/usecases/transfer_envelope_usecase.dart';

/// Overridden at `ProviderScope` app bootstrap (`AppDatabase.openDefault()`)
/// or in tests (`AppDatabase.inMemory()`).
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  throw UnimplementedError(
    'appDatabaseProvider must be overridden with an open AppDatabase instance.',
  );
});

/// Overridden at `ProviderScope` app bootstrap with bundled `assets/data/id_merchant_dict.json`.
final merchantDictionaryProvider = Provider<MerchantDictionary>((ref) {
  throw UnimplementedError(
    'merchantDictionaryProvider must be overridden with a loaded MerchantDictionary.',
  );
});

final settingsRepositoryProvider = Provider<ISettingsRepository>((ref) {
  return DriftSettingsRepository(ref.watch(appDatabaseProvider));
});

final periodRepositoryProvider = Provider<IPeriodRepository>((ref) {
  return DriftPeriodRepository(ref.watch(appDatabaseProvider));
});

final envelopeRepositoryProvider = Provider<IEnvelopeRepository>((ref) {
  return DriftEnvelopeRepository(ref.watch(appDatabaseProvider));
});

final transactionRepositoryProvider = Provider<ITransactionRepository>((ref) {
  return DriftTransactionRepository(ref.watch(appDatabaseProvider));
});

final merchantRuleRepositoryProvider = Provider<IMerchantRuleRepository>((ref) {
  return DriftMerchantRuleRepository(ref.watch(appDatabaseProvider));
});

final rewardGoalRepositoryProvider = Provider<IRewardGoalRepository>((ref) {
  return DriftRewardGoalRepository(ref.watch(appDatabaseProvider));
});

final categoryResolverProvider = Provider<CategoryResolver>((ref) {
  return CategoryResolver(
    ruleRepository: ref.watch(merchantRuleRepositoryProvider),
    dictionary: ref.watch(merchantDictionaryProvider),
  );
});

final quickTextAdapterProvider = Provider<QuickTextAdapter>((ref) {
  return QuickTextAdapter(
    categoryResolver: ref.watch(categoryResolverProvider),
  );
});

final manualFormAdapterProvider = Provider<ManualFormAdapter>((ref) {
  return ManualFormAdapter(
    categoryResolver: ref.watch(categoryResolverProvider),
  );
});

final allocatePaydayUseCaseProvider = Provider<AllocatePaydayUseCase>((ref) {
  return AllocatePaydayUseCase(
    periodRepository: ref.watch(periodRepositoryProvider),
    settingsRepository: ref.watch(settingsRepositoryProvider),
  );
});

final recordTransactionUseCaseProvider =
    Provider<RecordTransactionUseCase>((ref) {
  return RecordTransactionUseCase(
    transactionRepository: ref.watch(transactionRepositoryProvider),
    periodRepository: ref.watch(periodRepositoryProvider),
    envelopeRepository: ref.watch(envelopeRepositoryProvider),
    merchantRuleRepository: ref.watch(merchantRuleRepositoryProvider),
    settingsRepository: ref.watch(settingsRepositoryProvider),
  );
});

final transferEnvelopeUseCaseProvider =
    Provider<TransferEnvelopeUseCase>((ref) {
  return TransferEnvelopeUseCase(
    periodRepository: ref.watch(periodRepositoryProvider),
    envelopeRepository: ref.watch(envelopeRepositoryProvider),
  );
});

final closePeriodRolloverUseCaseProvider =
    Provider<ClosePeriodRolloverUseCase>((ref) {
  return ClosePeriodRolloverUseCase(
    periodRepository: ref.watch(periodRepositoryProvider),
    envelopeRepository: ref.watch(envelopeRepositoryProvider),
    rewardGoalRepository: ref.watch(rewardGoalRepositoryProvider),
  );
});

final appSettingsStreamProvider = StreamProvider<AppSettingsEntity>((ref) {
  return ref.watch(settingsRepositoryProvider).watchSettings();
});

final activePeriodStreamProvider = StreamProvider<BudgetPeriodEntity?>((ref) {
  return ref.watch(periodRepositoryProvider).watchActivePeriod();
});

final activeEnvelopesStreamProvider =
    StreamProvider<List<EnvelopeSummary>>((ref) {
  final periodRepo = ref.watch(periodRepositoryProvider);
  final envelopeRepo = ref.watch(envelopeRepositoryProvider);

  final controller = StreamController<List<EnvelopeSummary>>();
  StreamSubscription<List<EnvelopeSummary>>? innerSub;

  final outerSub = periodRepo.watchActivePeriod().listen(
    (activePeriod) {
      unawaited(innerSub?.cancel());
      innerSub = null;
      if (activePeriod == null) {
        if (!controller.isClosed) {
          controller.add(const <EnvelopeSummary>[]);
        }
        return;
      }
      innerSub = envelopeRepo.watchSummariesByPeriod(activePeriod.id).listen(
        (summaries) {
          if (!controller.isClosed) {
            controller.add(summaries);
          }
        },
        onError: (Object error, StackTrace stackTrace) {
          if (!controller.isClosed) {
            controller.addError(error, stackTrace);
          }
        },
      );
    },
    onError: (Object error, StackTrace stackTrace) {
      if (!controller.isClosed) {
        controller.addError(error, stackTrace);
      }
    },
  );

  ref.onDispose(() {
    unawaited(innerSub?.cancel());
    unawaited(outerSub.cancel());
    unawaited(controller.close());
  });

  return controller.stream;
});
