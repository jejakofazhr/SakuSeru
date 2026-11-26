import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';
import 'package:sakuseru/core/providers/app_toast_provider.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/data/local/app_database.dart';
import 'package:sakuseru/domain/entities/budget_period_entity.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/transaction_draft.dart';
import 'package:sakuseru/domain/entities/transaction_entity.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';
import 'package:sakuseru/domain/usecases/allocate_payday_usecase.dart';
import 'package:sakuseru/features/envelopes/transfer_envelope_sheet.dart';

void main() {
  final dict = MerchantDictionary.fromJsonString(
    File('assets/data/id_merchant_dict.json').readAsStringSync(),
  );

  Future<({BudgetPeriodEntity period, String makanId, String jajanId})> seedOverbudget(
    ProviderContainer container, {
    int makanAllocated = 1000000,
    int makanSpent = 0,
  }) async {
    final period = await container.read(allocatePaydayUseCaseProvider).execute(
          AllocatePaydayInput(
            totalIncome: 1500000,
            paydayDay: 25,
            referenceDate: DateTime(2026, 11, 26),
            periodLabel: 'Desember 2026',
            envelopes: <EnvelopeAllocationDraft>[
              EnvelopeAllocationDraft(
                name: 'Makan',
                type: EnvelopeType.expense,
                iconKey: 'ic_makan',
                colorToken: 'financeFood',
                allocatedAmount: makanAllocated,
                includeInSafeToSpend: true,
              ),
              const EnvelopeAllocationDraft(
                name: 'Jajan',
                type: EnvelopeType.expense,
                iconKey: 'ic_jajan',
                colorToken: 'financeSnack',
                allocatedAmount: 100000,
                includeInSafeToSpend: true,
              ),
            ],
          ),
        );

    final envs = await container
        .read(envelopeRepositoryProvider)
        .getSummariesByPeriod(period.id);
    final makanId = envs.firstWhere((e) => e.envelope.name == 'Makan').envelope.id;
    final jajanId = envs.firstWhere((e) => e.envelope.name == 'Jajan').envelope.id;

    // Push Jajan overbudget by -15.000 (115.000 spent against 100.000)
    await container.read(recordTransactionUseCaseProvider).execute(
          ConfirmedTransactionInput(
            periodId: period.id,
            merchantName: 'Nongkrong',
            totalAmount: 115000,
            source: InputSource.manual,
            occurredAt: DateTime(2026, 11, 26, 19),
            splits: <ConfirmedSplitInput>[
              ConfirmedSplitInput(envelopeId: jajanId, amount: 115000),
            ],
          ),
        );

    if (makanSpent > 0) {
      await container.read(recordTransactionUseCaseProvider).execute(
            ConfirmedTransactionInput(
              periodId: period.id,
              merchantName: 'Belanja Dapur',
              totalAmount: makanSpent,
              source: InputSource.manual,
              occurredAt: DateTime(2026, 11, 26, 20),
              splits: <ConfirmedSplitInput>[
                ConfirmedSplitInput(envelopeId: makanId, amount: makanSpent),
              ],
            ),
          );
    }

    return (period: period, makanId: makanId, jajanId: jajanId);
  }

  NeoButton transferCta(WidgetTester tester) {
    return tester.widget<NeoButton>(
      find.widgetWithText(NeoButton, 'PINDAHKAN SALDO'),
    );
  }

  group('TransferEnvelopeSheet', () {
    testWidgets('disables CTA until source chosen and amount <= source remaining, then rescues Jajan to Rp 0',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          merchantDictionaryProvider.overrideWithValue(dict),
        ],
      );
      addTearDown(container.dispose);

      late final ({BudgetPeriodEntity period, String makanId, String jajanId}) seeded;
      await tester.runAsync(() async {
        seeded = await seedOverbudget(container, makanAllocated: 100000);
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NeoTheme.lightThemeData(),
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => Center(
                  child: NeoButton(
                    label: 'Buka Rescue',
                    onPressed: () => TransferEnvelopeSheet.show(
                      context,
                      ref,
                      toEnvelopeId: seeded.jajanId,
                      suggestedAmount: 15000,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.runAsync(() async {
        await tester.tap(find.text('Buka Rescue'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pumpAndSettle();

      // No source selected -> CTA disabled
      expect(transferCta(tester).onPressed, isNull);

      // Select Makan (remaining Rp 100.000) -> CTA enabled for 15.000
      await tester.tap(find.text('Makan'));
      await tester.pumpAndSettle();
      expect(transferCta(tester).onPressed, isNotNull);

      // Push amount above 100.000 (+100rb -> 115.000) -> CTA disabled
      await tester.tap(find.text('+100rb'));
      await tester.pumpAndSettle();
      expect(transferCta(tester).onPressed, isNull);

      // Long-press backspace to clear, then enter 15.000
      await tester.longPress(find.byType(NeoNumpadKey).last);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(NeoNumpadKey, '1'));
      await tester.tap(find.widgetWithText(NeoNumpadKey, '5'));
      await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
      await tester.pumpAndSettle();
      expect(transferCta(tester).onPressed, isNotNull);

      await tester.runAsync(() async {
        await tester.tap(find.widgetWithText(NeoButton, 'PINDAHKAN SALDO'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();

      expect(find.byType(TransferEnvelopeSheet), findsNothing);

      late final List<EnvelopeSummary> after;
      await tester.runAsync(() async {
        after = await container
            .read(envelopeRepositoryProvider)
            .getSummariesByPeriod(seeded.period.id);
      });
      expect(after.firstWhere((e) => e.envelope.id == seeded.jajanId).remaining, 0);
      expect(after.firstWhere((e) => e.envelope.id == seeded.makanId).remaining, 85000);

      final toast = container.read(appToastProvider);
      expect(toast?.message, 'Rp 15.000 dipindahkan dari Makan ke Jajan');
      expect(toast?.undoTransactionId, isNull);
    });

    testWidgets('shows NeoNotice error when period closes before transfer and shows empty state when no surplus',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          merchantDictionaryProvider.overrideWithValue(dict),
        ],
      );
      addTearDown(container.dispose);

      late final ({BudgetPeriodEntity period, String makanId, String jajanId}) seeded;
      await tester.runAsync(() async {
        seeded = await seedOverbudget(container, makanAllocated: 100000);
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: NeoTheme.lightThemeData(),
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => Center(
                  child: NeoButton(
                    label: 'Buka Rescue',
                    onPressed: () => TransferEnvelopeSheet.show(
                      context,
                      ref,
                      toEnvelopeId: seeded.jajanId,
                      suggestedAmount: 15000,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.runAsync(() async {
        await tester.tap(find.text('Buka Rescue'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pumpAndSettle();

      await tester.tap(find.text('Makan'));
      await tester.pumpAndSettle();

      // Close period before tapping PINDAHKAN SALDO
      await tester.runAsync(() async {
        await container
            .read(closePeriodRolloverUseCaseProvider)
            .execute(periodId: seeded.period.id);
        await tester.tap(find.widgetWithText(NeoButton, 'PINDAHKAN SALDO'));
        await Future<void>.delayed(const Duration(milliseconds: 50));
      });
      await tester.pumpAndSettle();

      expect(find.byType(NeoNotice), findsOneWidget);
      expect(find.textContaining('Periode'), findsOneWidget);

      // Now test no-surplus empty state on a second clean DB
      final db2 = AppDatabase.inMemory();
      addTearDown(db2.close);
      final container2 = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db2),
          merchantDictionaryProvider.overrideWithValue(dict),
        ],
      );
      addTearDown(container2.dispose);

      late final ({BudgetPeriodEntity period, String makanId, String jajanId}) noSurplus;
      await tester.runAsync(() async {
        noSurplus = await seedOverbudget(
          container2,
          makanAllocated: 100000,
          makanSpent: 100000,
        );
      });

      await tester.pumpWidget(
        UncontrolledProviderScope(
          key: UniqueKey(),
          container: container2,
          child: MaterialApp(
            theme: NeoTheme.lightThemeData(),
            home: Scaffold(
              body: Consumer(
                builder: (context, ref, _) => Center(
                  child: NeoButton(
                    label: 'Buka Kosong',
                    onPressed: () => TransferEnvelopeSheet.show(
                      context,
                      ref,
                      toEnvelopeId: noSurplus.jajanId,
                      suggestedAmount: 15000,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.runAsync(() async {
        await tester.tap(find.text('Buka Kosong'));
        await Future<void>.delayed(const Duration(milliseconds: 20));
      });
      await tester.pumpAndSettle();

      expect(
        find.text('Belum ada pos dengan sisa saldo untuk dipinjam.'),
        findsOneWidget,
      );
    });
  });
}
