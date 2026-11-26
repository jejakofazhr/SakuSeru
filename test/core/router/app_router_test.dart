import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';
import 'package:sakuseru/core/providers/clock_provider.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/core/router/app_router.dart';
import 'package:sakuseru/domain/entities/app_settings_entity.dart';
import 'package:sakuseru/domain/entities/budget_period_entity.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';
import 'package:sakuseru/features/dashboard/dashboard_screen.dart';
import 'package:sakuseru/features/onboarding_payday/payday_ritual_screen.dart';
import 'package:sakuseru/main.dart';

void main() {
  final now = DateTime.utc(2026, 11, 26);
  final dict = MerchantDictionary.fromJsonString(
    File('assets/data/id_merchant_dict.json').readAsStringSync(),
  );

  final samplePeriod = BudgetPeriodEntity(
    id: 'p1',
    label: 'Desember 2026',
    startDate: '2026-11-25',
    endDate: '2026-12-24',
    totalIncome: 5000000,
    isClosed: false,
    createdAt: now,
    updatedAt: now,
  );

  final sampleSettings = AppSettingsEntity.initial(now).copyWith(
    displayName: 'Budi',
    currentStreak: 3,
  );

  Widget buildApp({
    required Stream<BudgetPeriodEntity?> periodStream,
  }) {
    return ProviderScope(
      overrides: [
        merchantDictionaryProvider.overrideWithValue(dict),
        clockProvider.overrideWithValue(() => DateTime(2026, 12, 13, 9)),
        activePeriodStreamProvider.overrideWith((ref) => periodStream),
        activeEnvelopesStreamProvider.overrideWith(
          (ref) => Stream<List<EnvelopeSummary>>.value(const <EnvelopeSummary>[]),
        ),
        appSettingsStreamProvider.overrideWith(
          (ref) => Stream<AppSettingsEntity>.value(sampleSettings),
        ),
      ],
      child: const SakuSeruApp(),
    );
  }

  group('AppRouter & AppShell', () {
    testWidgets('redirects to /payday-setup when there is no active period', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildApp(periodStream: Stream<BudgetPeriodEntity?>.value(null)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(PaydayRitualScreen), findsOneWidget);
    });

    testWidgets('lands on /home when an active period exists and redirects /payday-setup back to /home',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildApp(periodStream: Stream<BudgetPeriodEntity?>.value(samplePeriod)),
      );
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);

      final container = ProviderScope.containerOf(tester.element(find.byType(SakuSeruApp)));
      container.read(appRouterProvider).go('/payday-setup');
      await tester.pumpAndSettle();

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(find.byType(PaydayRitualScreen), findsNothing);
    });

    testWidgets('stays on /home without redirecting or throwing while activePeriodStreamProvider is loading',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final controller = StreamController<BudgetPeriodEntity?>();
      addTearDown(controller.close);

      await tester.pumpWidget(buildApp(periodStream: controller.stream));
      await tester.pump();

      expect(tester.takeException(), isNull);
      expect(find.byType(PaydayRitualScreen), findsNothing);
      expect(find.byType(DashboardScreen), findsOneWidget);
    });

    testWidgets('switches across 4 tabs, preserves Home branch element, and pushes /scan from FAB',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildApp(periodStream: Stream<BudgetPeriodEntity?>.value(samplePeriod)),
      );
      await tester.pumpAndSettle();

      final homeElementBefore = tester.element(find.byType(DashboardScreen));

      await tester.tap(find.text('Riwayat'));
      await tester.pumpAndSettle();
      expect(
        find.text('Dompet masih aman terkendali. Yuk catat transaksi pertamamu!'),
        findsOneWidget,
      );

      await tester.tap(find.text('Reward'));
      await tester.pumpAndSettle();
      expect(
        find.text('Kerja keras butuh apresiasi! Mau nabung buat apa?'),
        findsOneWidget,
      );

      await tester.tap(find.text('Atur'));
      await tester.pumpAndSettle();
      expect(
        find.text('100% tersimpan di HP-mu. Nggak ada server, nggak ada yang ngintip.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Home'));
      await tester.pumpAndSettle();
      final homeElementAfter = tester.element(find.byType(DashboardScreen));
      expect(identical(homeElementAfter, homeElementBefore), isTrue);

      await tester.tap(find.byType(NeoScanFab));
      await tester.pumpAndSettle();
      expect(
        find.text('Scan struk hadir di pembaruan berikutnya. Sementara itu, catat manual dulu ya.'),
        findsOneWidget,
      );
    });
  });
}
