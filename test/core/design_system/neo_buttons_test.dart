import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/components/neo_button.dart';
import 'package:sakuseru/core/design_system/components/neo_scan_fab.dart';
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

  group('NeoButton', () {
    testWidgets('renders exact NeoTheme variant colors, sm >=48dp hit target, and disabled state',
        (tester) async {
      final variants = <(NeoButtonVariant, Color)>[
        (NeoButtonVariant.primary, const Color(0xFFFFD426)),
        (NeoButtonVariant.secondary, const Color(0xFFFFFFFF)),
        (NeoButtonVariant.reward, const Color(0xFFFF6B9D)),
        (NeoButtonVariant.danger, const Color(0xFFFF4D6D)),
      ];

      for (final (variant, expectedColor) in variants) {
        int pressed = 0;
        await tester.pumpWidget(
          wrap(
            NeoButton(
              label: 'Aksi',
              variant: variant,
              size: NeoButtonSize.sm,
              leadingIcon: NeoIconKey.bolt,
              onPressed: () => pressed++,
            ),
          ),
        );

        expect(tester.getSize(find.byType(NeoButton)).height, greaterThanOrEqualTo(48));

        final container = tester.widget<Container>(
          find.descendant(of: find.byType(NeoSurface), matching: find.byType(Container)),
        );
        final decoration = container.decoration! as BoxDecoration;
        expect(decoration.color, expectedColor);

        await tester.tap(find.byType(NeoButton));
        await tester.pumpAndSettle();
        expect(pressed, 1);
      }

      // Disabled button
      await tester.pumpWidget(
        wrap(
          const NeoButton(
            label: 'Nonaktif',
            onPressed: null,
          ),
        ),
      );

      final disabledContainer = tester.widget<Container>(
        find.descendant(of: find.byType(NeoSurface), matching: find.byType(Container)),
      );
      final disabledDeco = disabledContainer.decoration! as BoxDecoration;
      expect(disabledDeco.color, const Color(0xFFF1EDE4));
      expect(disabledDeco.boxShadow, isNull);
    });
  });

  group('NeoScanFab', () {
    testWidgets('measures 56x56 and separates tap (scan) from long-press (quick entry)',
        (tester) async {
      int scanTaps = 0;
      int manualLongPresses = 0;

      await tester.pumpWidget(
        wrap(
          NeoScanFab(
            onTap: () => scanTaps++,
            onLongPress: () => manualLongPresses++,
          ),
        ),
      );

      expect(tester.getSize(find.byType(NeoScanFab)), const Size(56, 56));

      await tester.tap(find.byType(NeoScanFab));
      await tester.pumpAndSettle();
      expect(scanTaps, 1);
      expect(manualLongPresses, 0);

      await tester.longPress(find.byType(NeoScanFab));
      await tester.pumpAndSettle();
      expect(scanTaps, 1);
      expect(manualLongPresses, 1);
    });
  });
}
