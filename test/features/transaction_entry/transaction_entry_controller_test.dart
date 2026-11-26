import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/data/local/app_database.dart';
import 'package:sakuseru/domain/entities/budget_period_entity.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/transaction_entity.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';
import 'package:sakuseru/domain/usecases/allocate_payday_usecase.dart';
import 'package:sakuseru/features/transaction_entry/transaction_entry_controller.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;
  late BudgetPeriodEntity period;
  late List<EnvelopeSummary> envelopes;

  final dict = MerchantDictionary.fromJsonString(
    File('assets/data/id_merchant_dict.json').readAsStringSync(),
  );

  setUp(() async {
    db = AppDatabase.inMemory();
    container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        merchantDictionaryProvider.overrideWithValue(dict),
      ],
    );

    period = await container.read(allocatePaydayUseCaseProvider).execute(
          AllocatePaydayInput(
            displayName: 'Budi',
            totalIncome: 3000000,
            paydayDay: 25,
            referenceDate: DateTime(2026, 11, 26),
            periodLabel: 'Desember 2026',
            envelopes: const <EnvelopeAllocationDraft>[
              EnvelopeAllocationDraft(
                name: 'Makan',
                type: EnvelopeType.expense,
                iconKey: 'ic_makan',
                colorToken: 'financeFood',
                allocatedAmount: 1500000,
                includeInSafeToSpend: true,
              ),
              EnvelopeAllocationDraft(
                name: 'Jajan',
                type: EnvelopeType.expense,
                iconKey: 'ic_jajan',
                colorToken: 'financeSnack',
                allocatedAmount: 800000,
                includeInSafeToSpend: true,
              ),
              EnvelopeAllocationDraft(
                name: 'Bensin',
                type: EnvelopeType.expense,
                iconKey: 'ic_bensin',
                colorToken: 'financeTransport',
                allocatedAmount: 700000,
                includeInSafeToSpend: true,
              ),
            ],
          ),
        );
    envelopes = await container
        .read(envelopeRepositoryProvider)
        .getSummariesByPeriod(period.id);
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('TransactionEntryController', () {
    test('beginManual preselects first envelope without confirming category and rejects Rp 0 save',
        () async {
      final sub = container.listen(transactionEntryControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(transactionEntryControllerProvider.notifier);

      await notifier.beginManual();
      final initial = container.read(transactionEntryControllerProvider);
      expect(initial.envelopeId, envelopes.first.envelope.id);
      expect(initial.didUserConfirmCategory, isFalse);

      final txId = await notifier.save();
      expect(txId, isNull);
      expect(
        container.read(transactionEntryControllerProvider).errorMessage,
        contains('Rp 0'),
      );
    });

    test('Review Focus #2: untouched chip does not train merchant memory; tapped chip trains memory',
        () async {
      final sub = container.listen(transactionEntryControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(transactionEntryControllerProvider.notifier);
      final jajanId =
          envelopes.firstWhere((e) => e.envelope.name == 'Jajan').envelope.id;

      await notifier.beginManual();
      notifier.setMerchant('Kopi Kenangan');
      notifier.setAmount(28000);

      final firstTxId = await notifier.save();
      expect(firstTxId, isNotNull);
      expect(
        await container
            .read(merchantRuleRepositoryProvider)
            .findByNormalizedMerchant('kopi kenangan'),
        isNull,
      );

      await notifier.beginManual();
      notifier.setMerchant('Kopi Kenangan');
      notifier.setAmount(28000);
      notifier.selectEnvelope(jajanId);

      final secondTxId = await notifier.save();
      expect(secondTxId, isNotNull);
      final learned = await container
          .read(merchantRuleRepositoryProvider)
          .findByNormalizedMerchant('kopi kenangan');
      expect(learned?.preferredEnvelopeName, 'Jajan');
    });

    test('beginFromDraft preserves quickText source and applies edited amount to total and split',
        () async {
      final sub = container.listen(transactionEntryControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(transactionEntryControllerProvider.notifier);

      final draft = await container
          .read(quickTextAdapterProvider)
          .parse('pertalite 30rb', envelopes);
      notifier.beginFromDraft(draft);
      notifier.setAmount(35000);

      final txId = await notifier.save();
      expect(txId, isNotNull);

      final saved =
          await container.read(transactionRepositoryProvider).getById(txId!);
      expect(saved?.transaction.inputSource, InputSource.quickText);
      expect(saved?.transaction.totalAmount, 35000);
      expect(saved?.splits.single.amount, 35000);
    });

    test('Review Focus #3: rapid double save produces only one transaction row', () async {
      final sub = container.listen(transactionEntryControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(transactionEntryControllerProvider.notifier);

      await notifier.beginManual();
      notifier.setMerchant('Warteg');
      notifier.setAmount(22000);

      final results = await Future.wait<String?>(<Future<String?>>[
        notifier.save(),
        notifier.save(),
      ]);
      expect(results.whereType<String>().length, 1);

      final all =
          await container.read(transactionRepositoryProvider).watchByPeriod(period.id).first;
      expect(all, hasLength(1));
    });

    test('saving after period is closed returns null and exposes closed-period errorMessage',
        () async {
      final sub = container.listen(transactionEntryControllerProvider, (_, _) {});
      addTearDown(sub.close);
      final notifier = container.read(transactionEntryControllerProvider.notifier);

      await notifier.beginManual();
      notifier.setMerchant('Telat Catat');
      notifier.setAmount(15000);

      await container
          .read(closePeriodRolloverUseCaseProvider)
          .execute(periodId: period.id);

      final txId = await notifier.save();
      expect(txId, isNull);
      expect(
        container.read(transactionEntryControllerProvider).errorMessage,
        contains('Periode'),
      );
    });
  });
}
