import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/utils/idr_formatter.dart';

void main() {
  group('IdrFormatter', () {
    test('formats zero, thousands, millions, and billions with dot separators', () {
      expect(IdrFormatter.format(0), 'Rp 0');
      expect(IdrFormatter.format(72500), 'Rp 72.500');
      expect(IdrFormatter.format(1500000), 'Rp 1.500.000');
      expect(IdrFormatter.format(1500000000), 'Rp 1.500.000.000');
      expect(IdrFormatter.format(72500, withSpace: false), 'Rp72.500');
    });

    test('places Unicode minus sign before Rp for negative overbudget values', () {
      expect(IdrFormatter.format(-30000), '−Rp 30.000');
      expect(IdrFormatter.format(-30000, withSpace: false), '−Rp30.000');
      expect(IdrFormatter.formatDigits(-30000), '30.000');
    });

    test('formats compact Indonesian shorthand rb and jt', () {
      expect(IdrFormatter.formatCompact(0), 'Rp 0');
      expect(IdrFormatter.formatCompact(500), 'Rp 500');
      expect(IdrFormatter.formatCompact(50000), 'Rp 50rb');
      expect(IdrFormatter.formatCompact(1500000), 'Rp 1,5jt');
      expect(IdrFormatter.formatCompact(1260000), 'Rp 1,26jt');
      expect(IdrFormatter.formatCompact(-30000), '−Rp 30rb');
    });
  });
}
