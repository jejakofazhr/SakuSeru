import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';
import 'package:sakuseru/core/providers/clock_provider.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/data/local/app_database.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';
import 'package:sakuseru/domain/usecases/allocate_payday_usecase.dart';
import 'package:sakuseru/features/onboarding_payday/payday_ritual_controller.dart';
import 'package:sakuseru/features/onboarding_payday/payday_ritual_screen.dart';

void main() {
  final dict = MerchantDictionary.fromJsonString(
    File('assets/data/id_merchant_dict.json').readAsStringSync(),
  );

  Widget buildHarness(AppDatabase db) {
    final router = GoRouter(
      initialLocation: '/payday-setup',
      routes: <RouteBase>[
        GoRoute(
          path: '/payday-setup',
          builder: (context, state) => const PaydayRitualScreen(),
        ),
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(
            body: Center(child: Text('home-reached')),
          ),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        merchantDictionaryProvider.overrideWithValue(dict),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 26, 10)),
      ],
      child: MaterialApp.router(
        theme: NeoTheme.lightThemeData(),
        routerConfig: router,
      ),
    );
  }

  NeoButton buttonWithLabel(WidgetTester tester, String label) {
    return tester.widget<NeoButton>(
      find.widgetWithText(NeoButton, label),
    );
  }

  group('PaydayRitualScreen', () {
    testWidgets('completes all 3 steps with 50-30-20 template and navigates to /home',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(buildHarness(db));
      await tester.pumpAndSettle();

      // Step 1: Lanjut disabled at Rp 0
      expect(find.text('Gajian & Tanggal'), findsOneWidget);
      expect(buttonWithLabel(tester, 'Lanjut').onPressed, isNull);

      // Type 5.000.000 using '5' + '000' + '000'
      await tester.tap(find.widgetWithText(NeoNumpadKey, '5'));
      await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
      await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
      await tester.pumpAndSettle();

      expect(find.text('5.000.000'), findsOneWidget);
      expect(buttonWithLabel(tester, 'Lanjut').onPressed, isNotNull);

      // Step 2: Pilih Pos
      await tester.tap(find.widgetWithText(NeoButton, 'Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih Pos'), findsOneWidget);

      // Step 3: Bagi Amplop
      await tester.tap(find.widgetWithText(NeoButton, 'Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Bagi Amplop'), findsOneWidget);
      expect(find.text('Sisa Belum Dibagi'), findsOneWidget);

      // Leftover 5.000.000 -> final CTA disabled
      expect(
        buttonWithLabel(tester, 'KUNCI ANGGARAN BULAN INI!').onPressed,
        isNull,
      );

      await tester.tap(find.widgetWithText(NeoButton, 'Pakai Template 50-30-20'));
      await tester.pumpAndSettle();

      expect(
        buttonWithLabel(tester, 'KUNCI ANGGARAN BULAN INI!').onPressed,
        isNotNull,
      );

      final container = ProviderScope.containerOf(
        tester.element(find.byType(PaydayRitualScreen)),
      );
      await tester.runAsync(() async {
        await tester.tap(find.widgetWithText(NeoButton, 'KUNCI ANGGARAN BULAN INI!'));
        final deadline = DateTime.now().add(const Duration(seconds: 5));
        while (container.read(paydayRitualControllerProvider).isSubmitting &&
            DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      await tester.pumpAndSettle();

      expect(find.text('home-reached'), findsOneWidget);
    });

    testWidgets('shows NeoNotice error and stays on step 3 when submit fails', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      // Seed an already-open period so AllocatePaydayUseCase throws DomainValidationException
      final seedContainer = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(db),
          merchantDictionaryProvider.overrideWithValue(dict),
        ],
      );
      await seedContainer.read(allocatePaydayUseCaseProvider).execute(
            AllocatePaydayInput(
              totalIncome: 1000000,
              paydayDay: 25,
              referenceDate: DateTime(2026, 11, 26),
              periodLabel: 'Desember 2026',
              envelopes: const <EnvelopeAllocationDraft>[
                EnvelopeAllocationDraft(
                  name: 'Makan',
                  type: EnvelopeType.expense,
                  iconKey: 'ic_makan',
                  colorToken: 'financeFood',
                  allocatedAmount: 1000000,
                  includeInSafeToSpend: true,
                ),
              ],
            ),
          );
      seedContainer.dispose();

      await tester.pumpWidget(buildHarness(db));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(NeoNumpadKey, '2'));
      await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
      await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(NeoButton, 'Lanjut'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(NeoButton, 'Lanjut'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(NeoButton, 'Pakai Template 50-30-20'));
      await tester.pumpAndSettle();

      final container = ProviderScope.containerOf(
        tester.element(find.byType(PaydayRitualScreen)),
      );
      await tester.runAsync(() async {
        await tester.tap(find.widgetWithText(NeoButton, 'KUNCI ANGGARAN BULAN INI!'));
        final deadline = DateTime.now().add(const Duration(seconds: 5));
        while (container.read(paydayRitualControllerProvider).isSubmitting &&
            DateTime.now().isBefore(deadline)) {
          await Future<void>.delayed(const Duration(milliseconds: 10));
        }
      });
      await tester.pumpAndSettle();

      expect(find.byType(NeoNotice), findsOneWidget);
      expect(find.text('Bagi Amplop'), findsOneWidget);
      expect(find.text('home-reached'), findsNothing);
    });

    testWidgets('Android system Back steps backward from step 3 -> 2 -> 1 instead of exiting',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final db = AppDatabase.inMemory();
      addTearDown(db.close);

      await tester.pumpWidget(buildHarness(db));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(NeoNumpadKey, '3'));
      await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
      await tester.tap(find.widgetWithText(NeoNumpadKey, '000'));
      await tester.pumpAndSettle();

      await tester.tap(find.widgetWithText(NeoButton, 'Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Pilih Pos'), findsOneWidget);

      await tester.tap(find.widgetWithText(NeoButton, 'Lanjut'));
      await tester.pumpAndSettle();
      expect(find.text('Bagi Amplop'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Pilih Pos'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Gajian & Tanggal'), findsOneWidget);
    });
  });
}
