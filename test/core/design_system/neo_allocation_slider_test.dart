import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/design_system.dart';

void main() {
  Widget wrap(Widget child) {
    return MaterialApp(
      theme: NeoTheme.lightThemeData(),
      home: Scaffold(body: Center(child: SizedBox(width: 300, child: child))),
    );
  }

  Widget slider({
    int value = 0,
    int max = 1000000,
    required List<int> sink,
  }) {
    return wrap(
      NeoAllocationSlider(
        value: value,
        max: max,
        step: 10000,
        semanticLabel: 'Makan',
        onChanged: sink.add,
      ),
    );
  }

  Future<void> tapAtX(WidgetTester tester, double dx) async {
    final topLeft = tester.getTopLeft(find.byType(NeoAllocationSlider));
    await tester.tapAt(topLeft + Offset(dx, 24));
  }

  group('NeoAllocationSlider', () {
    testWidgets('maps taps to integer amounts snapped to the step', (tester) async {
      final values = <int>[];
      await tester.pumpWidget(slider(sink: values));

      await tapAtX(tester, 150);
      expect(values.last, 500000);

      await tapAtX(tester, 101);
      expect(values.last % 10000, 0);
      expect(values.last, 340000);

      await tapAtX(tester, 0.5);
      expect(values.last, 0);
    });

    testWidgets('dragging to the right edge reports exactly max', (tester) async {
      final values = <int>[];
      await tester.pumpWidget(slider(sink: values));

      final topLeft = tester.getTopLeft(find.byType(NeoAllocationSlider));
      await tester.dragFrom(topLeft + const Offset(10, 24), const Offset(290, 0));

      expect(values.last, 1000000);
    });

    testWidgets('never reports a non-zero amount when max is 0', (tester) async {
      final values = <int>[];
      await tester.pumpWidget(slider(max: 0, sink: values));

      await tapAtX(tester, 150);
      expect(values.every((v) => v == 0), isTrue);
    });

    testWidgets('exposes Rupiah semantics value and moves by step on increase/decrease',
        (tester) async {
      final handle = tester.ensureSemantics();
      final values = <int>[];
      await tester.pumpWidget(slider(value: 250000, sink: values));

      expect(tester.getSemantics(find.byType(NeoAllocationSlider)).value, 'Rp 250.000');

      final semFinder = find.semantics.byLabel('Makan');
      tester.semantics.increase(semFinder);
      expect(values.last, 260000);
      tester.semantics.decrease(semFinder);
      expect(values.last, 240000);

      await tester.pumpWidget(slider(value: 5000, sink: values));
      tester.semantics.decrease(semFinder);
      expect(values.last, 0);

      await tester.pumpWidget(slider(value: 995000, sink: values));
      tester.semantics.increase(semFinder);
      expect(values.last, 1000000);

      handle.dispose();
    });
  });
}
