import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/components/neo_icon_badge.dart';
import 'package:sakuseru/core/design_system/components/neo_pill_chip.dart';
import 'package:sakuseru/core/design_system/components/neo_progress_bar.dart';
import 'package:sakuseru/core/design_system/icons/neo_icon.dart';
import 'package:sakuseru/core/design_system/icons/neo_icon_key.dart';
import 'package:sakuseru/core/design_system/theme/neo_theme_extension.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: NeoTheme.lightThemeData(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  test('NeoIconKey resolves all storage keys and falls back to makan for unknown keys', () {
    expect(NeoIconKey.fromStorageKey('ic_jajan'), NeoIconKey.jajan);
    expect(NeoIconKey.fromStorageKey('ic_self_reward'), NeoIconKey.selfReward);
    expect(NeoIconKey.fromStorageKey('ic_unknown_xyz'), NeoIconKey.makan);

    for (final key in NeoIconKey.values) {
      expect(NeoIconKey.fromStorageKey(key.storageKey), key);
    }
  });

  testWidgets('NeoIcon paints all 22 vector icons and NeoIconBadge wraps NeoSurface', (tester) async {
    await tester.pumpWidget(
      wrap(
        Wrap(
          children: <Widget>[
            for (final key in NeoIconKey.values) NeoIcon(icon: key),
            const NeoIconBadge(
              icon: NeoIconKey.makan,
              backgroundColor: Color(0xFFA3E635),
            ),
          ],
        ),
      ),
    );

    expect(find.byType(NeoIcon), findsNWidgets(NeoIconKey.values.length + 1));
    expect(find.byType(NeoIconBadge), findsOneWidget);
  });

  testWidgets('NeoPillChip renders AI sparkle icon when enabled and fires onTap', (tester) async {
    bool tapped = false;
    await tester.pumpWidget(
      wrap(
        NeoPillChip(
          label: 'Jajan',
          leadingIcon: NeoIconKey.jajan,
          selected: true,
          showAiSparkle: true,
          onTap: () => tapped = true,
        ),
      ),
    );

    expect(find.text('Jajan'), findsOneWidget);
    expect(
      find.byWidgetPredicate((w) => w is NeoIcon && w.icon == NeoIconKey.aiSparkle),
      findsOneWidget,
    );

    await tester.tap(find.byType(NeoPillChip));
    await tester.pumpAndSettle();
    expect(tapped, isTrue);
  });

  testWidgets('NeoProgressBar colors safe, warning, and full-width overbudget states via BudgetCalculator',
      (tester) async {
    // 1. Safe (65% remaining)
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          width: 200,
          child: NeoProgressBar(allocated: 1200000, rolloverIn: 60000, totalSpent: 440000),
        ),
      ),
    );
    await tester.pumpAndSettle();

    AnimatedFractionallySizedBox sizedBox() => tester.widget<AnimatedFractionallySizedBox>(
          find.descendant(
            of: find.byType(NeoProgressBar),
            matching: find.byType(AnimatedFractionallySizedBox),
          ),
        );

    ColoredBox fillBox() => tester.widget<ColoredBox>(
          find.descendant(
            of: find.byType(AnimatedFractionallySizedBox),
            matching: find.byType(ColoredBox),
          ),
        );

    expect(fillBox().color, const Color(0xFF22C55E));
    expect(sizedBox().widthFactor, closeTo(820000 / 1260000, 0.001));

    // 2. Warning (20% remaining)
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          width: 200,
          child: NeoProgressBar(allocated: 400000, totalSpent: 320000),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(fillBox().color, const Color(0xFFFDE047));
    expect(sizedBox().widthFactor, closeTo(0.20, 0.001));

    // 3. Overbudget (totalSpent > allocated -> full crimson bar widthFactor == 1.0)
    await tester.pumpWidget(
      wrap(
        const SizedBox(
          width: 200,
          child: NeoProgressBar(allocated: 150000, totalSpent: 180000),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(fillBox().color, const Color(0xFFFF4D6D));
    expect(sizedBox().widthFactor, 1.0);
  });
}
