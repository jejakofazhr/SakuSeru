import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';

void main() {
  testWidgets('NeoCatalogScreen renders, scrolls all 6 sections, and runs live numpad + toast',
      (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(
      MaterialApp(
        theme: NeoTheme.lightThemeData(),
        home: const NeoCatalogScreen(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NeoCatalogScreen), findsOneWidget);
    expect(find.text('1. Palette & Elevation'), findsOneWidget);
    expect(tester.takeException(), isNull);

    final scrollable = find.byType(Scrollable).first;

    // Scroll down to section 6 (live NeoNumpad & NeoToast)
    await tester.scrollUntilVisible(
      find.text('6. Live Mechanical NeoNumpad & NeoToast'),
      350,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('SIMPAN CONTOH'),
      250,
      scrollable: scrollable,
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('+25rb'));
    await tester.pumpAndSettle();
    expect(find.text('25.000'), findsWidgets);

    await tester.tap(find.text('SIMPAN CONTOH'));
    await tester.pump();
    expect(find.byType(NeoToast), findsOneWidget);

    await tester.tap(find.text('UNDO'));
    await tester.pumpAndSettle();
    expect(find.byType(NeoToast), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
