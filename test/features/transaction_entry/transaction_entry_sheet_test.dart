import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';
import 'package:sakuseru/core/providers/app_toast_provider.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/domain/contracts/i_envelope_repository.dart';
import 'package:sakuseru/domain/contracts/i_merchant_rule_repository.dart';
import 'package:sakuseru/domain/contracts/i_period_repository.dart';
import 'package:sakuseru/domain/contracts/i_settings_repository.dart';
import 'package:sakuseru/domain/contracts/i_transaction_repository.dart';
import 'package:sakuseru/domain/entities/budget_period_entity.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/merchant_rule_entity.dart';
import 'package:sakuseru/domain/entities/transaction_draft.dart';
import 'package:sakuseru/domain/entities/transaction_entity.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';
import 'package:sakuseru/domain/usecases/record_transaction_usecase.dart';
import 'package:sakuseru/features/transaction_entry/transaction_entry_sheet.dart';

class _FakeRecordTransactionUseCase implements RecordTransactionUseCase {
  ConfirmedTransactionInput? lastInput;

  @override
  Future<String> execute(ConfirmedTransactionInput input) async {
    lastInput = input;
    return 'tx-recorded-1';
  }

  @override
  Future<void> undoTransaction(String transactionId, {DateTime? nowUtc}) async {}

  @override
  Future<void> restoreTransaction(String transactionId, {DateTime? nowUtc}) async {}

  @override
  IEnvelopeRepository get envelopeRepository => throw UnimplementedError();

  @override
  IMerchantRuleRepository get merchantRuleRepository => throw UnimplementedError();

  @override
  IPeriodRepository get periodRepository => throw UnimplementedError();

  @override
  ISettingsRepository get settingsRepository => throw UnimplementedError();

  @override
  ITransactionRepository get transactionRepository => throw UnimplementedError();
}

class _NoopMerchantRuleRepo implements IMerchantRuleRepository {
  const _NoopMerchantRuleRepo();

  @override
  Future<MerchantRuleEntity?> findByNormalizedMerchant(String normalizedMerchant) async => null;

  @override
  Future<List<MerchantRuleEntity>> getAllRules() async => const <MerchantRuleEntity>[];

  @override
  Stream<List<MerchantRuleEntity>> watchAllRules() =>
      Stream<List<MerchantRuleEntity>>.value(const <MerchantRuleEntity>[]);

  @override
  Future<void> learnRule({
    required String normalizedMerchant,
    required String preferredEnvelopeName,
    required DateTime nowUtc,
  }) async {}

  @override
  Future<void> deleteRule(String id) async {}
}

void main() {
  final now = DateTime.utc(2026, 11, 26);
  final dict = MerchantDictionary.fromJsonString(
    File('assets/data/id_merchant_dict.json').readAsStringSync(),
  );

  final period = BudgetPeriodEntity(
    id: 'p1',
    label: 'Desember 2026',
    startDate: '2026-11-25',
    endDate: '2026-12-24',
    totalIncome: 5000000,
    isClosed: false,
    createdAt: now,
    updatedAt: now,
  );

  EnvelopeSummary env(String id, String name, String icon, String color) {
    return EnvelopeSummary(
      envelope: EnvelopeEntity(
        id: id,
        periodId: 'p1',
        name: name,
        envelopeType: EnvelopeType.expense,
        iconKey: icon,
        colorToken: color,
        allocatedAmount: 500000,
        rolloverInAmount: 0,
        includeInSafeToSpend: true,
        sortOrder: 0,
        createdAt: now,
        updatedAt: now,
      ),
      totalSpent: 0,
    );
  }

  final envelopes = <EnvelopeSummary>[
    env('env-makan', 'Makan', 'ic_makan', 'financeFood'),
    env('env-jajan', 'Jajan', 'ic_jajan', 'financeSnack'),
    env('env-bensin', 'Bensin', 'ic_bensin', 'financeTransport'),
  ];

  Widget buildHarness({
    required _FakeRecordTransactionUseCase fakeRecord,
    TransactionDraft? draft,
  }) {
    return ProviderScope(
      overrides: [
        merchantDictionaryProvider.overrideWithValue(dict),
        merchantRuleRepositoryProvider.overrideWithValue(const _NoopMerchantRuleRepo()),
        activePeriodStreamProvider.overrideWith(
          (ref) => Stream<BudgetPeriodEntity?>.value(period),
        ),
        activeEnvelopesStreamProvider.overrideWith(
          (ref) => Stream<List<EnvelopeSummary>>.value(envelopes),
        ),
        recordTransactionUseCaseProvider.overrideWithValue(fakeRecord),
      ],
      child: MaterialApp(
        theme: NeoTheme.lightThemeData(),
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) {
              // Keep streams warm
              ref.watch(activePeriodStreamProvider);
              ref.watch(activeEnvelopesStreamProvider);
              return Center(
                child: NeoButton(
                  label: 'Buka Sheet',
                  onPressed: () =>
                      TransactionEntrySheet.show(context, ref, draft: draft),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  group('TransactionEntrySheet', () {
    testWidgets('manual mode starts at Rp 0 with CTA disabled, types 28.000, selects Jajan, and saves',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final fakeRecord = _FakeRecordTransactionUseCase();
      await tester.pumpWidget(buildHarness(fakeRecord: fakeRecord));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buka Sheet'));
      await tester.pumpAndSettle();

      final ctaBefore = tester.widget<NeoButton>(
        find.widgetWithText(NeoButton, 'SIMPAN & POTONG POS'),
      );
      expect(ctaBefore.onPressed, isNull);

      await tester.tap(find.widgetWithText(NeoNumpadKey, '2'));
      await tester.tap(find.widgetWithText(NeoNumpadKey, '8'));
      await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
      await tester.pumpAndSettle();

      expect(find.text('28.000'), findsOneWidget);

      await tester.tap(find.widgetWithText(NeoPillChip, 'Jajan'));
      await tester.pumpAndSettle();

      final ctaAfter = tester.widget<NeoButton>(
        find.widgetWithText(NeoButton, 'SIMPAN & POTONG POS'),
      );
      expect(ctaAfter.onPressed, isNotNull);

      await tester.tap(find.widgetWithText(NeoButton, 'SIMPAN & POTONG POS'));
      await tester.pumpAndSettle();

      expect(find.byType(TransactionEntrySheet), findsNothing);
      expect(fakeRecord.lastInput?.totalAmount, 28000);
      expect(fakeRecord.lastInput?.splits.single.envelopeId, 'env-jajan');
      expect(fakeRecord.lastInput?.didUserConfirmCategory, isTrue);

      final container = ProviderScope.containerOf(
        tester.element(find.byType(Scaffold)),
      );
      final toast = container.read(appToastProvider);
      expect(toast?.message, 'Rp 28.000 dipotong dari Jajan');
      expect(toast?.undoTransactionId, 'tx-recorded-1');
    });

    testWidgets('shows OCR low-confidence warning only on scan/QRIS drafts in 0.60..0.84',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final scanDraft = TransactionDraft(
        merchantName: 'Kopi Kenangan',
        totalAmount: 28000,
        occurredAt: now,
        source: InputSource.scanReceipt,
        confidence: 0.70,
        items: const <DraftSplitItem>[
          DraftSplitItem(
            envelopeId: 'env-jajan',
            amount: 28000,
            confidence: 0.70,
            matchTier: CategoryMatchTier.localDictionary,
          ),
        ],
      );

      final fakeRecord = _FakeRecordTransactionUseCase();
      await tester.pumpWidget(
        buildHarness(fakeRecord: fakeRecord, draft: scanDraft),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buka Sheet'));
      await tester.pumpAndSettle();

      expect(
        find.text('Cek angkanya ya, struk agak kurang jelas'),
        findsOneWidget,
      );
    });

    testWidgets('does not show OCR warning for quickText drafts', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final quickDraft = TransactionDraft(
        merchantName: 'Kopi Kenangan',
        totalAmount: 28000,
        occurredAt: now,
        source: InputSource.quickText,
        confidence: 0.70,
        items: const <DraftSplitItem>[
          DraftSplitItem(
            envelopeId: 'env-jajan',
            amount: 28000,
            confidence: 0.70,
            matchTier: CategoryMatchTier.localDictionary,
          ),
        ],
      );

      final fakeRecord = _FakeRecordTransactionUseCase();
      await tester.pumpWidget(
        buildHarness(fakeRecord: fakeRecord, draft: quickDraft),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Buka Sheet'));
      await tester.pumpAndSettle();

      expect(
        find.text('Cek angkanya ya, struk agak kurang jelas'),
        findsNothing,
      );
    });
  });
}
