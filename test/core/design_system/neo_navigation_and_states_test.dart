import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';

void main() {
  const neo = NeoTheme.standard();

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: NeoTheme.lightThemeData(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  NeoPressable tabOf(WidgetTester tester, String label) {
    return tester.widget<NeoPressable>(
      find.ancestor(of: find.text(label), matching: find.byType(NeoPressable)).first,
    );
  }

  group('NeoBottomNav', () {
    testWidgets('renders 4 tabs, maps taps to indexes, and wires the center FAB', (tester) async {
      final selected = <int>[];
      int scanTaps = 0;
      int scanLongPresses = 0;

      await tester.pumpWidget(
        wrap(
          NeoBottomNav(
            currentIndex: 0,
            onSelect: selected.add,
            onScanTap: () => scanTaps++,
            onScanLongPress: () => scanLongPresses++,
          ),
        ),
      );

      for (final label in <String>['Home', 'Riwayat', 'Reward', 'Atur']) {
        expect(find.text(label), findsOneWidget);
        final tabSize = tester.getSize(
          find.ancestor(of: find.text(label), matching: find.byType(NeoPressable)).first,
        );
        expect(tabSize.height, greaterThanOrEqualTo(48), reason: label);
      }

      await tester.tap(find.text('Riwayat'));
      await tester.tap(find.text('Reward'));
      await tester.tap(find.text('Atur'));
      await tester.tap(find.text('Home'));
      expect(selected, <int>[1, 2, 3, 0]);

      expect(tester.getSize(find.byType(NeoScanFab)), const Size(56, 56));
      await tester.tap(find.byType(NeoScanFab));
      expect(scanTaps, 1);
      await tester.longPress(find.byType(NeoScanFab));
      expect(scanLongPresses, 1);
    });

    testWidgets('paints only the current tab with brandPrimary', (tester) async {
      await tester.pumpWidget(
        wrap(
          NeoBottomNav(
            currentIndex: 0,
            onSelect: (_) {},
            onScanTap: () {},
            onScanLongPress: () {},
          ),
        ),
      );

      expect(tabOf(tester, 'Home').color, neo.brandPrimary);
      expect(tabOf(tester, 'Riwayat').color, isNot(neo.brandPrimary));
    });
  });

  group('NeoNotice', () {
    testWidgets('error tone paints crimson border and fires the action once', (tester) async {
      int actions = 0;
      await tester.pumpWidget(
        wrap(
          NeoNotice(
            message: 'Ups, pos Jajan kelewatan Rp 15.000.',
            tone: NeoNoticeTone.error,
            actionLabel: 'Tambal Pos',
            onAction: () => actions++,
          ),
        ),
      );

      expect(find.text('Ups, pos Jajan kelewatan Rp 15.000.'), findsOneWidget);
      final surface = tester.widget<NeoSurface>(
        find.descendant(of: find.byType(NeoNotice), matching: find.byType(NeoSurface)).first,
      );
      expect(surface.borderColor, neo.financeOverbudget);

      await tester.tap(find.text('Tambal Pos'));
      expect(actions, 1);
    });

    testWidgets('renders no action button without actionLabel', (tester) async {
      await tester.pumpWidget(wrap(const NeoNotice(message: 'Info saja')));
      expect(find.byType(NeoButton), findsNothing);
    });
  });

  group('NeoEmptyState and NeoSkeleton', () {
    testWidgets('empty state shows copy and fires its CTA', (tester) async {
      int taps = 0;
      await tester.pumpWidget(
        wrap(
          NeoEmptyState(
            icon: NeoIconKey.rekap,
            accentColor: neo.brandPrimary,
            title: 'Belum ada transaksi',
            message: 'Dompet masih aman terkendali.',
            actionLabel: 'Catat Sekarang',
            onAction: () => taps++,
          ),
        ),
      );

      expect(find.text('Belum ada transaksi'), findsOneWidget);
      expect(find.text('Dompet masih aman terkendali.'), findsOneWidget);
      await tester.tap(find.text('Catat Sekarang'));
      expect(taps, 1);
    });

    testWidgets('skeleton paints Warm Sand at the requested height', (tester) async {
      await tester.pumpWidget(wrap(const NeoSkeleton(width: 120, height: 36)));

      final surface = tester.widget<NeoSurface>(find.byType(NeoSurface));
      expect(surface.color, neo.surfaceMuted);
      expect(tester.getSize(find.byType(NeoSkeleton)).height, 36);
    });
  });

  group('showNeoBottomSheet', () {
    testWidgets('opens a NeoSheetFrame with its title', (tester) async {
      await tester.pumpWidget(
        wrap(
          Builder(
            builder: (context) => NeoButton(
              label: 'Buka',
              onPressed: () => showNeoBottomSheet<void>(
                context: context,
                builder: (_) => const NeoSheetFrame(
                  title: 'Pindah Saldo',
                  child: Text('isi sheet'),
                ),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Buka'));
      await tester.pumpAndSettle();

      expect(find.byType(NeoSheetFrame), findsOneWidget);
      expect(find.text('Pindah Saldo'), findsOneWidget);
      expect(find.text('isi sheet'), findsOneWidget);
    });
  });
}
