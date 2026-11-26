import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/design_system/theme/neo_theme_extension.dart';

void main() {
  group('NeoTheme.accentForToken', () {
    const neo = NeoTheme.standard();

    test('maps every finance token name to the matching theme color', () {
      expect(neo.accentForToken('brandPrimary'), neo.brandPrimary);
      expect(neo.accentForToken('financeSafe'), neo.financeSafe);
      expect(neo.accentForToken('financeWarning'), neo.financeWarning);
      expect(neo.accentForToken('financeOverbudget'), neo.financeOverbudget);
      expect(neo.accentForToken('financeReward'), neo.financeReward);
      expect(neo.accentForToken('financeSavings'), neo.financeSavings);
      expect(neo.accentForToken('financeTransport'), neo.financeTransport);
      expect(neo.accentForToken('financeFood'), neo.financeFood);
      expect(neo.accentForToken('financeSnack'), neo.financeSnack);
      expect(neo.accentForToken('financeAiGlow'), neo.financeAiGlow);
    });

    test('falls back to surfaceMuted for an unknown token', () {
      expect(neo.accentForToken('nope'), neo.surfaceMuted);
    });
  });
}
