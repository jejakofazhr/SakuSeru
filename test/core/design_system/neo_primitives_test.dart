import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/primitives/neo_input_shell.dart';
import 'package:sakuseru/core/design_system/primitives/neo_pressable.dart';
import 'package:sakuseru/core/design_system/primitives/neo_surface.dart';
import 'package:sakuseru/core/design_system/theme/neo_theme_extension.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: NeoTheme.lightThemeData(),
      home: Scaffold(body: Center(child: child)),
    );
  }

  group('NeoSurface', () {
    testWidgets('paints 2px ink border and 0-blur hard shadow offset (4, 4)', (tester) async {
      await tester.pumpWidget(
        wrap(
          const NeoSurface(
            child: SizedBox(width: 80, height: 40),
          ),
        ),
      );

      final container = tester.widget<Container>(
        find.descendant(of: find.byType(NeoSurface), matching: find.byType(Container)),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(
        decoration.border,
        Border.all(color: const Color(0xFF121212), width: 2.0),
      );
      expect(decoration.boxShadow, isNotNull);
      expect(decoration.boxShadow!.single.blurRadius, 0);
      expect(decoration.boxShadow!.single.spreadRadius, 0);
      expect(decoration.boxShadow!.single.offset, const Offset(4, 4));
      expect(decoration.boxShadow!.single.color, const Color(0xFF121212));
    });
  });

  group('NeoPressable', () {
    testWidgets('enforces >=48x48 hit target, collapses shadow on press, and fires onTap', (tester) async {
      int tapCount = 0;
      await tester.pumpWidget(
        wrap(
          NeoPressable(
            semanticLabel: 'Mini Action',
            onTap: () => tapCount++,
            child: const SizedBox(width: 20, height: 20),
          ),
        ),
      );

      final pressableFinder = find.byType(NeoPressable);
      final size = tester.getSize(pressableFinder);
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));

      // Press down and verify shadow collapses to null
      final gesture = await tester.startGesture(tester.getCenter(pressableFinder));
      await tester.pump(const Duration(milliseconds: 90));

      final pressedContainer = tester.widget<Container>(
        find.descendant(of: find.byType(NeoSurface), matching: find.byType(Container)),
      );
      final pressedDecoration = pressedContainer.decoration! as BoxDecoration;
      expect(pressedDecoration.boxShadow, isNull);

      await gesture.up();
      await tester.pumpAndSettle();
      expect(tapCount, 1);
    });

    testWidgets('disabled NeoPressable uses surfaceMuted, 0.55 opacity, and null shadow', (tester) async {
      await tester.pumpWidget(
        wrap(
          const NeoPressable(
            onTap: null,
            child: Text('Disabled'),
          ),
        ),
      );

      final opacity = tester.widget<Opacity>(
        find.descendant(of: find.byType(NeoPressable), matching: find.byType(Opacity)),
      );
      expect(opacity.opacity, 0.55);

      final container = tester.widget<Container>(
        find.descendant(of: find.byType(NeoSurface), matching: find.byType(Container)),
      );
      final decoration = container.decoration! as BoxDecoration;
      expect(decoration.color, const Color(0xFFF1EDE4));
      expect(decoration.boxShadow, isNull);

      // Pressing disabled NeoPressable must keep zero translation
      final gesture = await tester.startGesture(tester.getCenter(find.byType(NeoPressable)));
      await tester.pump(const Duration(milliseconds: 90));
      final transform = tester.widget<Transform>(
        find.descendant(of: find.byType(NeoPressable), matching: find.byType(Transform)),
      );
      expect(transform.transform.getTranslation().x, 0.0);
      expect(transform.transform.getTranslation().y, 0.0);
      await gesture.up();
      await tester.pump();
    });

    testWidgets('long-press-only NeoPressable leaves GestureDetector.onTap null and resets press on disable',
        (tester) async {
      int longPressCount = 0;
      await tester.pumpWidget(
        wrap(
          NeoPressable(
            onTap: null,
            onLongPress: () => longPressCount++,
            child: const Text('Hold Only'),
          ),
        ),
      );

      final detector = tester.widget<GestureDetector>(
        find.descendant(of: find.byType(NeoPressable), matching: find.byType(GestureDetector)),
      );
      expect(detector.onTap, isNull);
      expect(detector.onLongPress, isNotNull);

      await tester.longPress(find.byType(NeoPressable));
      await tester.pumpAndSettle();
      expect(longPressCount, 1);

      // Start press, then disable mid-press -> translation resets to zero
      final gesture = await tester.startGesture(tester.getCenter(find.byType(NeoPressable)));
      await tester.pump(const Duration(milliseconds: 90));

      await tester.pumpWidget(
        wrap(
          const NeoPressable(
            onTap: null,
            onLongPress: null,
            child: Text('Hold Only'),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final transform = tester.widget<Transform>(
        find.descendant(of: find.byType(NeoPressable), matching: find.byType(Transform)),
      );
      expect(transform.transform.getTranslation().x, 0.0);
      expect(transform.transform.getTranslation().y, 0.0);
      await gesture.up();
    });
  });

  group('NeoInputShell', () {
    testWidgets('switches shadow to brandPrimary on focus and financeOverbudget on error', (tester) async {
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      await tester.pumpWidget(
        wrap(
          NeoInputShell(
            focusNode: focusNode,
            labelText: 'Merchant',
            hintText: 'Kopi Kenangan',
          ),
        ),
      );

      Container surfaceContainer() => tester.widget<Container>(
            find.descendant(of: find.byType(NeoSurface), matching: find.byType(Container)),
          );

      // Default unfocused: inkPrimary shadow
      expect(
        (surfaceContainer().decoration! as BoxDecoration).boxShadow!.single.color,
        const Color(0xFF121212),
      );

      // Focus input: brandPrimary shadow
      await tester.tap(find.byType(TextField));
      await tester.pump();
      expect(
        (surfaceContainer().decoration! as BoxDecoration).boxShadow!.single.color,
        const Color(0xFFFFD426),
      );

      // Error state: financeOverbudget border & shadow + error caption rendered
      await tester.pumpWidget(
        wrap(
          NeoInputShell(
            focusNode: focusNode,
            labelText: 'Merchant',
            errorText: 'Nominal wajib diisi',
          ),
        ),
      );
      await tester.pump();

      final errDeco = surfaceContainer().decoration! as BoxDecoration;
      expect(
        errDeco.border,
        Border.all(color: const Color(0xFFFF4D6D), width: 2.0),
      );
      expect(errDeco.boxShadow!.single.color, const Color(0xFFFF4D6D));
      expect(find.text('Nominal wajib diisi'), findsOneWidget);
    });
  });
}
