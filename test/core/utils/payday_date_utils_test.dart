import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/core/utils/payday_date_utils.dart';

void main() {
  group('PaydayDateUtils', () {
    test('clamps payday 31 in Feb non-leap (2026), Feb leap (2028), and April', () {
      expect(PaydayDateUtils.clampedPaydayForMonth(2026, 2, 31), DateTime(2026, 2, 28));
      expect(PaydayDateUtils.clampedPaydayForMonth(2028, 2, 31), DateTime(2028, 2, 29));
      expect(PaydayDateUtils.clampedPaydayForMonth(2026, 4, 31), DateTime(2026, 4, 30));
      expect(PaydayDateUtils.clampedPaydayForMonth(2026, 5, 0), DateTime(2026, 5, 1));
    });

    test('computes cycle start and end for standard payday 25 across month and year boundaries', () {
      final novBounds = PaydayDateUtils.currentCycleBounds(
        referenceDate: DateTime(2026, 11, 26, 18, 45),
        paydayDay: 25,
      );
      expect(novBounds.startDate, DateTime(2026, 11, 25));
      expect(novBounds.endDate, DateTime(2026, 12, 24));

      final janEarlyBounds = PaydayDateUtils.currentCycleBounds(
        referenceDate: DateTime(2026, 1, 10),
        paydayDay: 25,
      );
      expect(janEarlyBounds.startDate, DateTime(2025, 12, 25));
      expect(janEarlyBounds.endDate, DateTime(2026, 1, 24));
    });

    test('computes cycle bounds when payday is 31 across Jan -> Feb -> Mar 2026', () {
      final midFeb = PaydayDateUtils.currentCycleBounds(
        referenceDate: DateTime(2026, 2, 10),
        paydayDay: 31,
      );
      expect(midFeb.startDate, DateTime(2026, 1, 31));
      expect(midFeb.endDate, DateTime(2026, 2, 27));

      final onClampedFebPayday = PaydayDateUtils.currentCycleBounds(
        referenceDate: DateTime(2026, 2, 28),
        paydayDay: 31,
      );
      expect(onClampedFebPayday.startDate, DateTime(2026, 2, 28));
      expect(onClampedFebPayday.endDate, DateTime(2026, 3, 30));
    });

    test('formats and parses ISO YYYY-MM-DD dates deterministically', () {
      final date = DateTime(2026, 2, 9, 15, 20);
      expect(PaydayDateUtils.toIsoDate(date), '2026-02-09');
      expect(PaydayDateUtils.parseIsoDate('2026-02-09'), DateTime(2026, 2, 9));
    });

    test('parseIsoDate rejects calendar overflow, unpadded dates, and malformed strings', () {
      expect(() => PaydayDateUtils.parseIsoDate('2026-02-31'), throwsFormatException);
      expect(() => PaydayDateUtils.parseIsoDate('2026-13-01'), throwsFormatException);
      expect(() => PaydayDateUtils.parseIsoDate('2026-00-10'), throwsFormatException);
      expect(() => PaydayDateUtils.parseIsoDate('2026-2-9'), throwsFormatException);
      expect(() => PaydayDateUtils.parseIsoDate('bukan-tanggal'), throwsFormatException);
    });
  });
}
