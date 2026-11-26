import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';
import 'package:sakuseru/core/providers/clock_provider.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/data/local/app_database.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';
import 'package:sakuseru/features/dashboard/dashboard_screen.dart';
import 'package:sakuseru/features/envelopes/envelope_detail_screen.dart';
import 'package:sakuseru/features/envelopes/transfer_envelope_sheet.dart';
import 'package:sakuseru/features/onboarding_payday/payday_ritual_screen.dart';
import 'package:sakuseru/features/transaction_entry/transaction_entry_sheet.dart';
import 'package:sakuseru/main.dart';

void main() {
  final dict = MerchantDictionary.fromJsonString(
    File('assets/data/id_merchant_dict.json').readAsStringSync(),
  );

  Future<void> waitForCondition(
    WidgetTester tester,
    bool Function() predicate, {
    Duration timeout = const Duration(seconds: 5),
  }) async {
    final deadline = DateTime.now().add(timeout);
    while (!predicate() && DateTime.now().isBefore(deadline)) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 15)),
      );
      await tester.pump();
    }
    await tester.pumpAndSettle();
  }

  testWidgets(
      'End-to-end Milestone 3 flow: Payday Ritual -> Dashboard -> Quick Text -> Undo -> Overbudget Rescue',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final db = AppDatabase.inMemory();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        merchantDictionaryProvider.overrideWithValue(dict),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 26, 14, 20)),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const SakuSeruApp(),
      ),
    );

    // 1. Redirects automatically to PaydayRitualScreen when SQLite has no active period
    await waitForCondition(
      tester,
      () => find.byType(PaydayRitualScreen).evaluate().isNotEmpty,
    );
    expect(find.byType(PaydayRitualScreen), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Budi');
    await tester.tap(find.widgetWithText(NeoNumpadKey, '5'));
    await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
    await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(NeoButton, 'Lanjut'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NeoButton, 'Lanjut'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(NeoButton, 'Pakai Template 50-30-20'));
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await tester.tap(
        find.widgetWithText(NeoButton, 'KUNCI ANGGARAN BULAN INI!'),
      );
    });
    await waitForCondition(
      tester,
      () =>
          find.byType(DashboardScreen).evaluate().isNotEmpty &&
          find.byType(NeoFolderCard).evaluate().length == 6,
    );

    // 2. Dashboard shows greeting, Safe-to-Spend hero, and 6 envelope cards
    expect(find.text('Halo, Budi!'), findsOneWidget);
    expect(find.byType(NeoFolderCard), findsNWidgets(6));
    expect(find.text('750.000'), findsNWidgets(2)); // Jajan & Self-Reward

    // 3. Quick Text: "kopi kenangan 28rb" -> Jajan guessed -> Save -> Toast -> Undo
    await tester.enterText(find.byType(TextField), 'kopi kenangan 28rb');
    await tester.runAsync(() async {
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await waitForCondition(
      tester,
      () => find.byType(TransactionEntrySheet).evaluate().isNotEmpty,
    );

    final jajanChip = tester.widget<NeoPillChip>(
      find.widgetWithText(NeoPillChip, 'Jajan'),
    );
    expect(jajanChip.selected, isTrue);

    await tester.runAsync(() async {
      await tester.tap(
        find.widgetWithText(NeoButton, 'SIMPAN & POTONG POS'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    await waitForCondition(
      tester,
      () => find.text('722.000').evaluate().isNotEmpty,
    );

    expect(find.text('Rp 28.000 dipotong dari Jajan'), findsOneWidget);
    expect(find.text('UNDO'), findsOneWidget);

    await tester.runAsync(() async {
      await tester.tap(find.text('UNDO'));
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    await waitForCondition(
      tester,
      () => find.text('750.000').evaluate().length == 2,
    );
    expect(find.byType(NeoToast), findsNothing);

    // 4. Push Jajan (-50.000) overbudget via FAB long-press manual sheet (Rp 800.000)
    await tester.longPress(find.byType(NeoScanFab));
    await tester.pumpAndSettle();
    expect(find.byType(TransactionEntrySheet), findsOneWidget);

    await tester.tap(find.widgetWithText(NeoPillChip, 'Jajan'));
    await tester.tap(find.widgetWithText(NeoNumpadKey, '8'));
    await tester.tap(find.widgetWithText(NeoNumpadKey, '0'));
    await tester.tap(find.widgetWithText(NeoNumpadKey, '0'));
    await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await tester.tap(
        find.widgetWithText(NeoButton, 'SIMPAN & POTONG POS'),
      );
      await Future<void>.delayed(const Duration(milliseconds: 30));
    });
    await waitForCondition(
      tester,
      () => find.text('JEBOL').evaluate().isNotEmpty,
    );

    // Drain Undo toast timer before navigating to EnvelopeDetailScreen
    await tester.pump(const Duration(seconds: 5));

    // 5. Open Jajan detail and rescue from Makan (833.334 -> 783.334, Jajan -> Rp 0)
    await tester.tap(find.text('Tambal Pos'));
    await waitForCondition(
      tester,
      () => find.byType(EnvelopeDetailScreen).evaluate().isNotEmpty,
    );

    await tester.runAsync(() async {
      await tester.tap(find.text('Tambal Pos'));
      await Future<void>.delayed(const Duration(milliseconds: 20));
    });
    await waitForCondition(
      tester,
      () => find.byType(TransferEnvelopeSheet).evaluate().isNotEmpty,
    );

    await tester.tap(find.text('Makan'));
    await tester.pumpAndSettle();

    await tester.runAsync(() async {
      await tester.tap(find.widgetWithText(NeoButton, 'PINDAHKAN SALDO'));
      await Future<void>.delayed(const Duration(milliseconds: 40));
    });
    await tester.pumpAndSettle();

    late final List<EnvelopeSummary> finalSummaries;
    await tester.runAsync(() async {
      final activePeriod =
          await container.read(periodRepositoryProvider).getActivePeriod();
      finalSummaries = await container
          .read(envelopeRepositoryProvider)
          .getSummariesByPeriod(activePeriod!.id);
    });

    final finalJajan =
        finalSummaries.firstWhere((e) => e.envelope.name == 'Jajan');
    final finalMakan =
        finalSummaries.firstWhere((e) => e.envelope.name == 'Makan');
    expect(finalJajan.remaining, 0);
    expect(finalMakan.remaining, 783334);

    await waitForCondition(
      tester,
      () => find.text('−Rp').evaluate().isEmpty,
    );
    expect(find.text('0'), findsWidgets);

    // Clean teardown of streams & SQLite
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() async {
      container.dispose();
      await db.close();
      await Future<void>.delayed(Duration.zero);
    });
  });
}
