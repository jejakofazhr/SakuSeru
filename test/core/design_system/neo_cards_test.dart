import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/components/neo_folder_card.dart';
import 'package:sakuseru/core/design_system/components/neo_safe_to_spend_card.dart';
import 'package:sakuseru/core/design_system/icons/neo_icon_key.dart';
import 'package:sakuseru/core/design_system/primitives/neo_surface.dart';
import 'package:sakuseru/core/design_system/theme/neo_theme_extension.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: NeoTheme.lightThemeData(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('NeoFolderCard', () {
    testWidgets('renders healthy Makan card with 65% tab, Rp 820.000, and limit caption',
        (tester) async {
      bool tapped = false;
      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 175,
            child: NeoFolderCard(
              name: 'Makan',
              icon: NeoIconKey.makan,
              accentColor: const Color(0xFFA3E635),
              allocated: 1200000,
              rolloverIn: 60000,
              totalSpent: 440000,
              onTap: () => tapped = true,
            ),
          ),
        ),
      );

      expect(find.text('65%'), findsOneWidget);
      expect(find.text('Makan'), findsOneWidget);
      expect(find.text('Rp'), findsOneWidget);
      expect(find.text('820.000'), findsOneWidget);
      expect(find.text('dari Rp 1.260.000'), findsOneWidget);

      await tester.tap(find.byType(NeoFolderCard));
      await tester.pumpAndSettle();
      expect(tapped, isTrue);
    });

    testWidgets('renders overbudget Self-Reward card with JEBOL tab and −Rp 30.000',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 175,
            child: NeoFolderCard(
              name: 'Self-Reward',
              icon: NeoIconKey.selfReward,
              accentColor: Color(0xFFFF6B9D),
              allocated: 150000,
              totalSpent: 180000,
            ),
          ),
        ),
      );

      expect(find.text('JEBOL'), findsOneWidget);
      expect(find.text('−Rp'), findsOneWidget);
      expect(find.text('30.000'), findsOneWidget);
    });

    testWidgets('fits two cards side-by-side inside a 390px viewport with zero overflow',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(390, 844));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        MaterialApp(
          theme: NeoTheme.lightThemeData(),
          home: const Scaffold(
            body: Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: NeoFolderCard(
                      name: 'Tabungan',
                      icon: NeoIconKey.tabungan,
                      accentColor: Color(0xFF8B5CF6),
                      allocated: 1500000,
                      totalSpent: 0,
                    ),
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: NeoFolderCard(
                      name: 'Self-Reward',
                      icon: NeoIconKey.selfReward,
                      accentColor: Color(0xFFFF6B9D),
                      allocated: 150000,
                      totalSpent: 180000,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.text('1.500.000'), findsOneWidget);
      expect(find.text('JEBOL'), findsOneWidget);
    });
  });

  group('NeoSafeToSpendCard', () {
    testWidgets('renders daily safe-to-spend hero and switches surface tone when 0',
        (tester) async {
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 350,
            child: NeoSafeToSpendCard(
              safeToSpendToday: 72500,
              daysUntilPayday: 12,
              totalFlexibleRemaining: 870000,
              streakCount: 7,
            ),
          ),
        ),
      );

      expect(find.text('Rp'), findsOneWidget);
      expect(find.text('72.500'), findsOneWidget);
      expect(find.text('12 hari menuju gajian'), findsOneWidget);
      expect(find.text('dari Rp 870.000 sisa pos fleksibel'), findsOneWidget);

      Container heroContainer() => tester.widget<Container>(
            find.descendant(of: find.byType(NeoSafeToSpendCard), matching: find.byType(Container)).first,
          );

      expect((heroContainer().decoration! as BoxDecoration).color, const Color(0xFFFFD426));

      // Zero safe-to-spend -> supportive Coral Pink (financeReward)
      await tester.pumpWidget(
        wrap(
          const SizedBox(
            width: 350,
            child: NeoSafeToSpendCard(
              safeToSpendToday: 0,
              daysUntilPayday: 5,
              totalFlexibleRemaining: 0,
            ),
          ),
        ),
      );
      await tester.pump();

      final rootSurface = tester.widget<NeoSurface>(
        find.descendant(of: find.byType(NeoSafeToSpendCard), matching: find.byType(NeoSurface)).first,
      );
      expect(rootSurface.color, const Color(0xFFFF6B9D));
    });
  });
}
