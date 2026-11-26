import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';
import 'package:sakuseru/core/providers/clock_provider.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/domain/contracts/i_merchant_rule_repository.dart';
import 'package:sakuseru/domain/entities/app_settings_entity.dart';
import 'package:sakuseru/domain/entities/budget_period_entity.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/merchant_rule_entity.dart';
import 'package:sakuseru/domain/services/category_resolver.dart';
import 'package:sakuseru/features/dashboard/dashboard_screen.dart';
import 'package:sakuseru/features/transaction_entry/transaction_entry_sheet.dart';

class _EmptyMerchantRuleRepo implements IMerchantRuleRepository {
  const _EmptyMerchantRuleRepo();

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
    currentStreak: 7,
  );

  EnvelopeSummary env(
    String id,
    String name, {
    required String icon,
    required String color,
    required int allocated,
    required int spent,
    bool flexible = true,
    EnvelopeType type = EnvelopeType.expense,
  }) {
    return EnvelopeSummary(
      envelope: EnvelopeEntity(
        id: id,
        periodId: 'p1',
        name: name,
        envelopeType: type,
        iconKey: icon,
        colorToken: color,
        allocatedAmount: allocated,
        rolloverInAmount: 0,
        includeInSafeToSpend: flexible,
        sortOrder: 0,
        createdAt: now,
        updatedAt: now,
      ),
      totalSpent: spent,
    );
  }

  final sixEnvelopes = <EnvelopeSummary>[
    env('env-makan', 'Makan', icon: 'ic_makan', color: 'financeFood', allocated: 1260000, spent: 440000),
    env('env-jajan', 'Jajan', icon: 'ic_jajan', color: 'financeSnack', allocated: 400000, spent: 320000),
    env('env-bensin', 'Bensin', icon: 'ic_bensin', color: 'financeTransport', allocated: 500000, spent: 200000, flexible: false),
    env('env-reward', 'Self-Reward', icon: 'ic_self_reward', color: 'financeReward', allocated: 150000, spent: 180000, type: EnvelopeType.selfReward),
    env('env-tabungan', 'Tabungan', icon: 'ic_tabungan', color: 'financeSavings', allocated: 1500000, spent: 0, flexible: false, type: EnvelopeType.savings),
    env('env-tagihan', 'Tagihan', icon: 'ic_tagihan', color: 'brandPrimary', allocated: 1000000, spent: 750000, flexible: false, type: EnvelopeType.fixedBill),
  ];

  Widget buildDashboardHarness({
    required Stream<BudgetPeriodEntity?> Function() periodStreamFactory,
    required List<EnvelopeSummary> envelopes,
    DateTime? today,
  }) {
    final router = GoRouter(
      initialLocation: '/home',
      routes: <RouteBase>[
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(body: DashboardScreen()),
        ),
        GoRoute(
          path: '/payday-setup',
          builder: (context, state) => const Scaffold(body: Text('payday-setup-route')),
        ),
        GoRoute(
          path: '/envelopes/:id',
          builder: (context, state) => Scaffold(
            body: Text('envelope-route:${state.pathParameters['id']}'),
          ),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        merchantDictionaryProvider.overrideWithValue(dict),
        merchantRuleRepositoryProvider.overrideWithValue(const _EmptyMerchantRuleRepo()),
        clockProvider.overrideWithValue(() => today ?? DateTime(2026, 12, 13, 9)),
        activePeriodStreamProvider.overrideWith((ref) => periodStreamFactory()),
        activeEnvelopesStreamProvider.overrideWith(
          (ref) => Stream<List<EnvelopeSummary>>.value(envelopes),
        ),
        appSettingsStreamProvider.overrideWith(
          (ref) => Stream<AppSettingsEntity>.value(sampleSettings),
        ),
      ],
      child: MaterialApp.router(
        theme: NeoTheme.lightThemeData(),
        routerConfig: router,
      ),
    );
  }

  group('DashboardScreen', () {
    testWidgets('renders greeting, Rp 72.500 hero, 6 folder cards with zero overflow, and routes on tap',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildDashboardHarness(
          periodStreamFactory: () => Stream<BudgetPeriodEntity?>.value(samplePeriod),
          envelopes: sixEnvelopes,
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('Halo, Budi!'), findsOneWidget);
      expect(find.text('72.500'), findsOneWidget);
      expect(find.text('12 hari menuju gajian'), findsOneWidget);

      // Scroll down to verify all 6 cards including 9-digit Tabungan (1.500.000) and JEBOL
      expect(find.byType(NeoFolderCard), findsNWidgets(6));
      expect(find.text('JEBOL'), findsOneWidget);
      expect(find.text('1.500.000'), findsOneWidget);

      // Overbudget notice names Self-Reward and routes via Tambal Pos
      expect(find.textContaining('Self-Reward'), findsWidgets);
      await tester.tap(find.text('Tambal Pos'));
      await tester.pumpAndSettle();
      expect(find.text('envelope-route:env-reward'), findsOneWidget);
    });

    testWidgets('tapping a NeoFolderCard routes to its envelope detail', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildDashboardHarness(
          periodStreamFactory: () => Stream<BudgetPeriodEntity?>.value(samplePeriod),
          envelopes: sixEnvelopes.sublist(0, 2),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Makan'));
      await tester.pumpAndSettle();
      expect(find.text('envelope-route:env-makan'), findsOneWidget);
    });

    testWidgets('renders empty state when active period is null and CTA navigates to /payday-setup',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildDashboardHarness(
          periodStreamFactory: () => Stream<BudgetPeriodEntity?>.value(null),
          envelopes: const <EnvelopeSummary>[],
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Gajian udah masuk? Yuk bagi ke amplop!'),
        findsOneWidget,
      );
      await tester.tap(find.byType(NeoButton));
      await tester.pumpAndSettle();
      expect(find.text('payday-setup-route'), findsOneWidget);
    });

    testWidgets('renders skeletons while loading', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final pending = StreamController<BudgetPeriodEntity?>();
      addTearDown(pending.close);

      await tester.pumpWidget(
        buildDashboardHarness(
          periodStreamFactory: () => pending.stream,
          envelopes: const <EnvelopeSummary>[],
        ),
      );
      await tester.pump();

      expect(find.byType(NeoSkeleton), findsWidgets);
      expect(find.byType(NeoFolderCard), findsNothing);
    });

    testWidgets('reloads stream when Muat Ulang Database Lokal is tapped after error',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      int subscriptions = 0;
      await tester.pumpWidget(
        buildDashboardHarness(
          periodStreamFactory: () {
            subscriptions++;
            if (subscriptions == 1) {
              return Stream<BudgetPeriodEntity?>.error(StateError('gagal baca'));
            }
            return Stream<BudgetPeriodEntity?>.value(samplePeriod);
          },
          envelopes: sixEnvelopes.sublist(0, 2),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Muat Ulang Database Lokal'), findsOneWidget);
      await tester.tap(find.text('Muat Ulang Database Lokal'));
      await tester.pumpAndSettle();

      expect(subscriptions, 2);
      expect(find.text('Halo, Budi!'), findsOneWidget);
    });

    testWidgets('Review Focus #4: overdue period shows info notice and clamps to 1 hari menuju gajian',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildDashboardHarness(
          periodStreamFactory: () => Stream<BudgetPeriodEntity?>.value(samplePeriod),
          envelopes: sixEnvelopes.sublist(0, 2),
          today: DateTime(2026, 12, 28, 10),
        ),
      );
      await tester.pumpAndSettle();

      expect(
        find.text('Periode ini sudah melewati tanggal gajian berikutnya.'),
        findsOneWidget,
      );
      expect(find.text('1 hari menuju gajian'), findsOneWidget);
    });

    testWidgets('zero Safe-to-Spend renders Coral Pink hero, REHAT DULU HARI INI, and Atur Ulang Pos',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final overspent = <EnvelopeSummary>[
        env('env-makan', 'Makan', icon: 'ic_makan', color: 'financeFood', allocated: 100000, spent: 120000),
        env('env-jajan', 'Jajan', icon: 'ic_jajan', color: 'financeSnack', allocated: 100000, spent: 160000),
      ];

      await tester.pumpWidget(
        buildDashboardHarness(
          periodStreamFactory: () => Stream<BudgetPeriodEntity?>.value(samplePeriod),
          envelopes: overspent,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('REHAT DULU HARI INI'), findsOneWidget);
      expect(find.text('Atur Ulang Pos'), findsOneWidget);

      await tester.tap(find.text('Atur Ulang Pos'));
      await tester.pumpAndSettle();
      expect(find.text('envelope-route:env-jajan'), findsOneWidget);
    });

    testWidgets('QuickTextBar shows inline error on invalid text and opens seeded sheet on pertalite 30rb',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final quickEnvs = <EnvelopeSummary>[
        env('env-makan', 'Makan', icon: 'ic_makan', color: 'financeFood', allocated: 1000000, spent: 0),
        env('env-bensin', 'Bensin', icon: 'ic_bensin', color: 'financeTransport', allocated: 500000, spent: 0),
      ];

      await tester.pumpWidget(
        buildDashboardHarness(
          periodStreamFactory: () => Stream<BudgetPeriodEntity?>.value(samplePeriod),
          envelopes: quickEnvs,
        ),
      );
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField), 'kopi');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byType(TransactionEntrySheet), findsNothing);
      expect(find.textContaining('nominal Rupiah'), findsOneWidget);

      await tester.enterText(find.byType(TextField), 'pertalite 30rb');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();

      expect(find.byType(TransactionEntrySheet), findsOneWidget);
      expect(find.text('30.000'), findsOneWidget);
      final bensinChip = tester.widget<NeoPillChip>(
        find.widgetWithText(NeoPillChip, 'Bensin'),
      );
      expect(bensinChip.selected, isTrue);
    });
  });
}
