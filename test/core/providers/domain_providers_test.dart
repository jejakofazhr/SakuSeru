import 'dart:async';
import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/data/local/app_database.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/transaction_draft.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';
import 'package:sakuseru/domain/usecases/allocate_payday_usecase.dart';

void main() {
  test('Riverpod domain_providers graph wires DB, adapters, UseCases, and reactive streams',
      () async {
    final db = AppDatabase.inMemory();
    final dict = MerchantDictionary.fromJsonString(
      File('assets/data/id_merchant_dict.json').readAsStringSync(),
    );

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        merchantDictionaryProvider.overrideWithValue(dict),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await db.close();
    });

    // Keep Riverpod 3 StreamProviders actively subscribed (mirrors WidgetRef.watch)
    final initialTwoCompleter = Completer<List<EnvelopeSummary>>();
    final envelopesSub = container.listen<AsyncValue<List<EnvelopeSummary>>>(
      activeEnvelopesStreamProvider,
      (_, next) {
        final list = next.value;
        if (list != null && list.length == 2 && !initialTwoCompleter.isCompleted) {
          initialTwoCompleter.complete(list);
        }
      },
    );
    final streakUpdatedCompleter = Completer<int>();
    final settingsSub = container.listen(
      appSettingsStreamProvider,
      (_, next) {
        final s = next.value;
        if (s != null && s.currentStreak == 1 && !streakUpdatedCompleter.isCompleted) {
          streakUpdatedCompleter.complete(s.currentStreak);
        }
      },
    );
    addTearDown(() {
      envelopesSub.close();
      settingsSub.close();
    });

    final period = await container.read(allocatePaydayUseCaseProvider).execute(
          AllocatePaydayInput(
            displayName: 'Sari',
            totalIncome: 4000000,
            paydayDay: 25,
            referenceDate: DateTime(2026, 11, 26),
            periodLabel: 'Desember 2026',
            envelopes: const <EnvelopeAllocationDraft>[
              EnvelopeAllocationDraft(
                name: 'Bensin',
                type: EnvelopeType.expense,
                iconKey: 'ic_bensin',
                colorToken: 'financeTransport',
                allocatedAmount: 500000,
                includeInSafeToSpend: true,
              ),
              EnvelopeAllocationDraft(
                name: 'Makan',
                type: EnvelopeType.expense,
                iconKey: 'ic_makan',
                colorToken: 'financeFood',
                allocatedAmount: 1500000,
                includeInSafeToSpend: true,
              ),
            ],
          ),
        );

    final initialEnvelopes =
        await initialTwoCompleter.future.timeout(const Duration(seconds: 5));
    expect(initialEnvelopes, hasLength(2));

    final updatedCompleter = Completer<List<EnvelopeSummary>>();
    final watchUpdateSub = container.listen<AsyncValue<List<EnvelopeSummary>>>(
      activeEnvelopesStreamProvider,
      (_, next) {
        final list = next.value;
        if (list != null &&
            list.any((e) => e.envelope.name == 'Bensin' && e.remaining == 470000) &&
            !updatedCompleter.isCompleted) {
          updatedCompleter.complete(list);
        }
      },
    );
    addTearDown(watchUpdateSub.close);

    final draft = await container
        .read(quickTextAdapterProvider)
        .parse('pertalite 30rb', initialEnvelopes);
    expect(draft.totalAmount, 30000);

    await container.read(recordTransactionUseCaseProvider).execute(
          ConfirmedTransactionInput(
            periodId: period.id,
            merchantName: draft.merchantName,
            totalAmount: draft.totalAmount,
            source: draft.source,
            occurredAt: DateTime(2026, 11, 26, 9, 0),
            splits: <ConfirmedSplitInput>[
              for (final item in draft.items)
                ConfirmedSplitInput(
                  envelopeId: item.envelopeId,
                  amount: item.amount,
                  itemSummary: item.itemSummary,
                ),
            ],
          ),
        );

    final streamedAfterTx =
        await updatedCompleter.future.timeout(const Duration(seconds: 5));
    expect(
      streamedAfterTx.firstWhere((e) => e.envelope.name == 'Bensin').remaining,
      470000,
    );

    final updatedStreak =
        await streakUpdatedCompleter.future.timeout(const Duration(seconds: 5));
    expect(updatedStreak, 1);
    final settings = container.read(appSettingsStreamProvider).value!;
    expect(settings.displayName, 'Sari');
    expect(settings.currentStreak, 1);
  });
}
