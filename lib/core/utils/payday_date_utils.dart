/// Pure calendar cycle math for payday-anchored monthly periods (`docs/database.md` §3.2).
///
/// Uses integer year/month/day constructors (never `Duration(days: 30)`) so
/// short months (Feb 28/29, Apr/Jun/Sep/Nov 30) and DST boundaries never drift.
abstract final class PaydayDateUtils {
  static const List<String> _monthNames = <String>[
    'Januari',
    'Februari',
    'Maret',
    'April',
    'Mei',
    'Juni',
    'Juli',
    'Agustus',
    'September',
    'Oktober',
    'November',
    'Desember',
  ];

  static int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

  /// Indonesian period label from the cycle end date (`'Desember 2026'`).
  static String periodLabel(DateTime endDate) =>
      '${_monthNames[endDate.month - 1]} ${endDate.year}';

  /// Clamps [paydayDay] (`1..31`) to `[1, daysInMonth(year, month)]`.
  static DateTime clampedPaydayForMonth(int year, int month, int paydayDay) {
    final maxDay = daysInMonth(year, month);
    final clamped = paydayDay.clamp(1, maxDay);
    return DateTime(year, month, clamped);
  }

  /// Computes inclusive `[startDate, endDate]` for the payday cycle containing [referenceDate].
  static ({DateTime startDate, DateTime endDate}) currentCycleBounds({
    required DateTime referenceDate,
    required int paydayDay,
  }) {
    final refDay = DateTime(referenceDate.year, referenceDate.month, referenceDate.day);
    final thisMonthPayday = clampedPaydayForMonth(refDay.year, refDay.month, paydayDay);

    if (!refDay.isBefore(thisMonthPayday)) {
      final nextYear = refDay.month == 12 ? refDay.year + 1 : refDay.year;
      final nextMonth = refDay.month == 12 ? 1 : refDay.month + 1;
      final nextPayday = clampedPaydayForMonth(nextYear, nextMonth, paydayDay);
      final endDate = DateTime(nextPayday.year, nextPayday.month, nextPayday.day - 1);
      return (startDate: thisMonthPayday, endDate: endDate);
    }

    final prevYear = refDay.month == 1 ? refDay.year - 1 : refDay.year;
    final prevMonth = refDay.month == 1 ? 12 : refDay.month - 1;
    final prevPayday = clampedPaydayForMonth(prevYear, prevMonth, paydayDay);
    final endDate = DateTime(
      thisMonthPayday.year,
      thisMonthPayday.month,
      thisMonthPayday.day - 1,
    );
    return (startDate: prevPayday, endDate: endDate);
  }

  /// Formats a date as ISO `YYYY-MM-DD` for SQLite `TEXT` columns.
  static String toIsoDate(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static final RegExp _isoDatePattern = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

  /// Parses an ISO `YYYY-MM-DD` string into a local midnight [DateTime],
  /// rejecting unpadded strings or out-of-range calendar dates (e.g. `2026-02-31`).
  static DateTime parseIsoDate(String ymd) {
    final match = _isoDatePattern.firstMatch(ymd);
    if (match == null) {
      throw FormatException('Invalid YYYY-MM-DD date: $ymd');
    }
    final year = int.parse(match.group(1)!);
    final month = int.parse(match.group(2)!);
    final day = int.parse(match.group(3)!);

    if (month < 1 || month > 12) {
      throw FormatException('Month out of range (1..12) in date: $ymd');
    }
    final maxDay = daysInMonth(year, month);
    if (day < 1 || day > maxDay) {
      throw FormatException('Day out of range (1..$maxDay) in date: $ymd');
    }
    return DateTime(year, month, day);
  }
}
