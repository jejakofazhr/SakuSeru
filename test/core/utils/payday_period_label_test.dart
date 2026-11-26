import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/utils/payday_date_utils.dart';

void main() {
  group('PaydayDateUtils.periodLabel', () {
    test('formats Indonesian month name and year of the cycle end date', () {
      expect(PaydayDateUtils.periodLabel(DateTime(2026, 12, 24)), 'Desember 2026');
      expect(PaydayDateUtils.periodLabel(DateTime(2027, 2, 24)), 'Februari 2027');
    });

    test('uses 12 distinct month names', () {
      final labels = <String>{
        for (int m = 1; m <= 12; m++) PaydayDateUtils.periodLabel(DateTime(2026, m, 1)),
      };
      expect(labels.length, 12);
    });
  });
}
