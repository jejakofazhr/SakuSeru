import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/components/neo_numpad.dart';
import 'package:sakuseru/core/design_system/components/neo_toast.dart';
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

  group('NeoNumpad & NeoNumpadController', () {
    testWidgets('handles 000 guard at 0, digits, +10rb shortcut, backspace, and long-press clear',
        (tester) async {
      final controller = NeoNumpadController();
      addTearDown(controller.dispose);

      await tester.pumpWidget(
        wrap(
          SizedBox(
            width: 350,
            child: NeoNumpad(controller: controller),
          ),
        ),
      );

      // Tapping 000 at 0 stays 0
      await tester.tap(find.text('000'));
      await tester.pumpAndSettle();
      expect(controller.value, 0);

      // Tap 2 -> 8 -> 000 => 28.000
      await tester.tap(find.text('2'));
      await tester.pump();
      await tester.tap(find.text('8'));
      await tester.pump();
      await tester.tap(find.text('000'));
      await tester.pumpAndSettle();
      expect(controller.value, 28000);

      // Tap +10rb => 38.000
      await tester.tap(find.text('+10rb'));
      await tester.pumpAndSettle();
      expect(controller.value, 38000);

      // Tap backspace => 3.800
      final backspaceFinder = find.ancestor(
        of: find.byWidgetPredicate((w) => w is NeoIcon && w.icon == NeoIconKey.backspace),
        matching: find.byType(GestureDetector),
      );
      await tester.tap(backspaceFinder.first);
      await tester.pumpAndSettle();
      expect(controller.value, 3800);

      // Long-press backspace => 0
      await tester.longPress(backspaceFinder.first);
      await tester.pumpAndSettle();
      expect(controller.value, 0);
    });

    test('clamps digits, triple-zero, and shortcuts at maxAmount 999_999_999_999', () {
      final controller = NeoNumpadController(999999999990);
      addTearDown(controller.dispose);

      controller.addShortcut(100000);
      expect(controller.value, NeoNumpadController.maxAmount);

      controller.inputDigit(9);
      expect(controller.value, NeoNumpadController.maxAmount);

      controller.value = 5000000000;
      controller.inputTripleZero();
      expect(controller.value, NeoNumpadController.maxAmount);
    });
  });

  group('NeoToast', () {
    testWidgets('invokes onUndo on UNDO tap and auto-dismisses after 4 seconds', (tester) async {
      int undoCalls = 0;
      int dismissCalls = 0;

      await tester.pumpWidget(
        wrap(
          NeoToast(
            message: 'Tersimpan ke Pos Jajan',
            onUndo: () => undoCalls++,
            onDismissed: () => dismissCalls++,
          ),
        ),
      );

      expect(find.text('Tersimpan ke Pos Jajan'), findsOneWidget);
      await tester.tap(find.text('UNDO'));
      await tester.pump();
      expect(undoCalls, 1);

      // Fresh mount for 4s auto-dismiss check
      await tester.pumpWidget(
        wrap(
          NeoToast(
            key: const ValueKey<String>('toast-2'),
            message: 'Tersimpan ke Pos Makan',
            onDismissed: () => dismissCalls++,
          ),
        ),
      );

      await tester.pump(const Duration(seconds: 3));
      expect(dismissCalls, 0);

      await tester.pump(const Duration(seconds: 1));
      expect(dismissCalls, 1);
    });

    testWidgets('cancels internal timer cleanly when disposed after 1 second', (tester) async {
      int dismissCalls = 0;

      await tester.pumpWidget(
        wrap(
          NeoToast(
            message: 'Tes timer dispose',
            onDismissed: () => dismissCalls++,
          ),
        ),
      );

      await tester.pump(const Duration(seconds: 1));
      await tester.pumpWidget(wrap(const SizedBox.shrink()));
      expect(dismissCalls, 0);
    });
  });
}
