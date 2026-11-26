import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sakuseru/core/design_system/components/neo_currency_text.dart';
import 'package:sakuseru/core/design_system/theme/neo_theme_extension.dart';

void main() {
  test('NeoTheme maps exact elevation offsets and tokens from docs/design.md', () {
    const theme = NeoTheme.standard();
    expect(theme.shadowOffsetFor(NeoElevation.none), Offset.zero);
    expect(theme.shadowOffsetFor(NeoElevation.sm), const Offset(2, 2));
    expect(theme.shadowOffsetFor(NeoElevation.md), const Offset(4, 4));
    expect(theme.shadowOffsetFor(NeoElevation.lg), const Offset(6, 6));
    expect(theme.surfaceCanvas, const Color(0xFFFAF7F0));
    expect(theme.surfaceCard, const Color(0xFFFFFFFF));
    expect(theme.surfaceMuted, const Color(0xFFF1EDE4));
    expect(theme.inkPrimary, const Color(0xFF121212));
    expect(theme.inkSecondary, const Color(0xFF4A4A4A));
    expect(theme.brandPrimary, const Color(0xFFFFD426));
    expect(theme.financeSafe, const Color(0xFF22C55E));
    expect(theme.financeWarning, const Color(0xFFFDE047));
    expect(theme.financeOverbudget, const Color(0xFFFF4D6D));
    expect(theme.financeReward, const Color(0xFFFF6B9D));
  });

  testWidgets('NeoCurrencyText activates FontFeature.tabularFigures and negative prefix', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NeoTheme.lightThemeData(),
        home: const Scaffold(
          body: NeoCurrencyText(amount: -30000, scale: NeoCurrencyScale.card),
        ),
      ),
    );

    expect(find.text('−Rp'), findsOneWidget);
    expect(find.text('30.000'), findsOneWidget);

    final amountText = tester.widget<Text>(find.text('30.000'));
    expect(amountText.style?.fontFeatures, contains(const FontFeature.tabularFigures()));
  });

  testWidgets('NeoCurrencyText supports positive sign and hidden prefix', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NeoTheme.lightThemeData(),
        home: const Scaffold(
          body: Column(
            children: [
              NeoCurrencyText(amount: 72500, scale: NeoCurrencyScale.hero, showPlusSign: true),
              NeoCurrencyText(amount: 15000, scale: NeoCurrencyScale.compact, showPrefix: false),
            ],
          ),
        ),
      ),
    );

    expect(find.text('+Rp'), findsOneWidget);
    expect(find.text('72.500'), findsOneWidget);
    expect(find.text('15.000'), findsOneWidget);
  });

  testWidgets('NeoCurrencyText preserves negative and positive signs when showPrefix is false',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: NeoTheme.lightThemeData(),
        home: const Scaffold(
          body: Column(
            children: [
              NeoCurrencyText(amount: -30000, scale: NeoCurrencyScale.compact, showPrefix: false),
              NeoCurrencyText(
                amount: 25000,
                scale: NeoCurrencyScale.compact,
                showPrefix: false,
                showPlusSign: true,
              ),
            ],
          ),
        ),
      ),
    );

    expect(find.text('−30.000'), findsOneWidget);
    expect(find.text('+25.000'), findsOneWidget);
  });
}
