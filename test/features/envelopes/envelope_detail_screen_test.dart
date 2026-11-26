import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';
import 'package:sakuseru/core/providers/domain_providers.dart';
import 'package:sakuseru/core/providers/presentation_providers.dart';
import 'package:sakuseru/domain/entities/budget_period_entity.dart';
import 'package:sakuseru/domain/entities/envelope_entity.dart';
import 'package:sakuseru/domain/entities/transaction_entity.dart';
import 'package:sakuseru/features/envelopes/envelope_detail_screen.dart';
import 'package:sakuseru/features/envelopes/transfer_envelope_sheet.dart';

void main() {
  final now = DateTime.utc(2026, 11, 26, 7, 20);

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

  EnvelopeSummary makeEnv({
    required String id,
    required String name,
    required String icon,
    required String color,
    required int allocated,
    int rolloverIn = 0,
    required int spent,
  }) {
    return EnvelopeSummary(
      envelope: EnvelopeEntity(
        id: id,
        periodId: 'p1',
        name: name,
        envelopeType: EnvelopeType.expense,
        iconKey: icon,
        colorToken: color,
        allocatedAmount: allocated,
        rolloverInAmount: rolloverIn,
        includeInSafeToSpend: true,
        sortOrder: 0,
        createdAt: now,
        updatedAt: now,
      ),
      totalSpent: spent,
    );
  }

  Widget buildDetailHarness({
    required String envelopeId,
    required List<EnvelopeSummary> envelopes,
    List<TransactionWithSplits> transactions = const <TransactionWithSplits>[],
  }) {
    final router = GoRouter(
      initialLocation: '/envelopes/$envelopeId',
      routes: <RouteBase>[
        GoRoute(
          path: '/home',
          builder: (context, state) => const Scaffold(body: Text('home-screen')),
        ),
        GoRoute(
          path: '/envelopes/:id',
          builder: (context, state) => EnvelopeDetailScreen(
            envelopeId: state.pathParameters['id'] ?? '',
          ),
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        activePeriodStreamProvider.overrideWith(
          (ref) => Stream<BudgetPeriodEntity?>.value(period),
        ),
        activeEnvelopesStreamProvider.overrideWith(
          (ref) => Stream<List<EnvelopeSummary>>.value(envelopes),
        ),
        envelopeTransactionsProvider(envelopeId).overrideWith(
          (ref) => Stream<List<TransactionWithSplits>>.value(transactions),
        ),
      ],
      child: MaterialApp.router(
        theme: NeoTheme.lightThemeData(),
        routerConfig: router,
      ),
    );
  }

  group('EnvelopeDetailScreen', () {
    testWidgets('healthy Makan shows 65%, Rp 820.000, +Rp 60.000 rollover, and no rescue notice',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final makan = makeEnv(
        id: 'env-makan',
        name: 'Makan',
        icon: 'ic_makan',
        color: 'financeFood',
        allocated: 1200000,
        rolloverIn: 60000,
        spent: 440000,
      );

      await tester.pumpWidget(
        buildDetailHarness(
          envelopeId: 'env-makan',
          envelopes: <EnvelopeSummary>[makan],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('65%'), findsOneWidget);
      expect(find.text('820.000'), findsOneWidget);
      expect(find.text('+Rp'), findsOneWidget);
      expect(find.text('60.000'), findsOneWidget);
      expect(find.text('Tambal Pos'), findsNothing);
      expect(find.text('Belum ada transaksi di pos ini.'), findsOneWidget);
    });

    testWidgets('overbudget Jajan (-15.000) shows JEBOL, rescue notice, and opens prefilled TransferEnvelopeSheet',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final makan = makeEnv(
        id: 'env-makan',
        name: 'Makan',
        icon: 'ic_makan',
        color: 'financeFood',
        allocated: 1200000,
        spent: 200000,
      );
      final jajan = makeEnv(
        id: 'env-jajan',
        name: 'Jajan',
        icon: 'ic_jajan',
        color: 'financeSnack',
        allocated: 100000,
        spent: 115000,
      );

      await tester.pumpWidget(
        buildDetailHarness(
          envelopeId: 'env-jajan',
          envelopes: <EnvelopeSummary>[makan, jajan],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('JEBOL'), findsOneWidget);
      expect(find.text('−Rp'), findsWidgets);
      expect(find.text('15.000'), findsWidgets);
      expect(find.text('Tambal Pos'), findsOneWidget);

      await tester.tap(find.text('Tambal Pos'));
      await tester.pumpAndSettle();

      expect(find.byType(TransferEnvelopeSheet), findsOneWidget);
      expect(find.text('15.000'), findsWidgets);
    });

    testWidgets('Review Focus #5: borrowed-from envelope shows −Rp 15.000 Pinjaman antar pos and transfer row has no Undo',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final sourceEnv = makeEnv(
        id: 'env-makan',
        name: 'Makan',
        icon: 'ic_makan',
        color: 'financeFood',
        allocated: 1200000,
        rolloverIn: -15000,
        spent: 0,
      );

      await tester.pumpWidget(
        buildDetailHarness(
          envelopeId: 'env-makan',
          envelopes: <EnvelopeSummary>[sourceEnv],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pinjaman antar pos'), findsOneWidget);
      expect(find.text('−Rp'), findsOneWidget);
      expect(find.text('15.000'), findsOneWidget);

      // Destination with expense (-28.000) and envelopeTransfer (+15.000, zero Undo)
      final destEnv = makeEnv(
        id: 'env-jajan',
        name: 'Jajan',
        icon: 'ic_jajan',
        color: 'financeSnack',
        allocated: 100000,
        rolloverIn: 15000,
        spent: 28000,
      );
      final txs = <TransactionWithSplits>[
        TransactionWithSplits(
          transaction: TransactionEntity(
            id: 'tx-transfer',
            periodId: 'p1',
            txType: TransactionType.envelopeTransfer,
            merchantName: 'Pinjam dari Makan ke Jajan',
            totalAmount: 15000,
            inputSource: InputSource.manual,
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ),
          splits: <TransactionSplitEntity>[
            TransactionSplitEntity(
              id: 's-1',
              transactionId: 'tx-transfer',
              envelopeId: 'env-jajan',
              amount: 15000,
              createdAt: now,
              updatedAt: now,
            ),
          ],
        ),
        TransactionWithSplits(
          transaction: TransactionEntity(
            id: 'tx-exp',
            periodId: 'p1',
            txType: TransactionType.expense,
            merchantName: 'Kopi Kenangan',
            totalAmount: 28000,
            inputSource: InputSource.quickText,
            occurredAt: now,
            createdAt: now,
            updatedAt: now,
          ),
          splits: <TransactionSplitEntity>[
            TransactionSplitEntity(
              id: 's-2',
              transactionId: 'tx-exp',
              envelopeId: 'env-jajan',
              amount: 28000,
              createdAt: now,
              updatedAt: now,
            ),
          ],
        ),
      ];

      await tester.pumpWidget(
        ProviderScope(
          key: UniqueKey(),
          overrides: [
            activePeriodStreamProvider.overrideWith(
              (ref) => Stream<BudgetPeriodEntity?>.value(period),
            ),
            activeEnvelopesStreamProvider.overrideWith(
              (ref) => Stream<List<EnvelopeSummary>>.value(<EnvelopeSummary>[destEnv]),
            ),
            envelopeTransactionsProvider('env-jajan').overrideWith(
              (ref) => Stream<List<TransactionWithSplits>>.value(txs),
            ),
          ],
          child: MaterialApp(
            theme: NeoTheme.lightThemeData(),
            home: const EnvelopeDetailScreen(envelopeId: 'env-jajan'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pinjam dari Makan ke Jajan'), findsOneWidget);
      expect(find.text('Kopi Kenangan'), findsOneWidget);
      expect(find.text('+Rp'), findsWidgets);
      expect(find.text('−Rp'), findsOneWidget);
      expect(find.text('28.000'), findsNWidgets(2));
      expect(find.text('UNDO'), findsNothing);
    });

    testWidgets('unknown envelope id shows empty state with back action', (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        buildDetailHarness(
          envelopeId: 'env-missing',
          envelopes: const <EnvelopeSummary>[],
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Pos Tidak Ditemukan'), findsOneWidget);
    });

    testWidgets('rescued envelope at remaining == 0 does not render kelewatan Rp 0 banner',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      final rescuedJajan = makeEnv(
        id: 'env-jajan',
        name: 'Jajan',
        icon: 'ic_jajan',
        color: 'financeSnack',
        allocated: 100000,
        rolloverIn: 15000,
        spent: 115000,
      );

      await tester.pumpWidget(
        buildDetailHarness(
          envelopeId: 'env-jajan',
          envelopes: <EnvelopeSummary>[rescuedJajan],
        ),
      );
      await tester.pumpAndSettle();

      expect(rescuedJajan.remaining, 0);
      expect(find.text('Tambal Pos'), findsNothing);
    });
  });
}
