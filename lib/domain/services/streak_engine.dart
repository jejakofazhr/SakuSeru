import 'dart:math' as math;

import '../../core/utils/payday_date_utils.dart';
import '../entities/app_settings_entity.dart';

/// Pure daily streak & weekly streak-freeze calculator (`docs/prd.md` §4.4, `docs/database.md` §2.A).
abstract final class StreakEngine {
  /// Returns ISO-8601 week key `'YYYY-Www'` (Monday-start).
  static String isoWeekKey(DateTime localDate) {
    final dayUtc = DateTime.utc(localDate.year, localDate.month, localDate.day);
    final nearestThursday = dayUtc.add(Duration(days: 4 - dayUtc.weekday));
    final isoYear = nearestThursday.year;
    final jan1 = DateTime.utc(isoYear, 1, 1);
    final weekNumber = (nearestThursday.difference(jan1).inDays ~/ 7) + 1;
    return '$isoYear-W${weekNumber.toString().padLeft(2, '0')}';
  }

  static AppSettingsEntity registerActivity({
    required AppSettingsEntity current,
    required DateTime activityLocalTime,
    DateTime? updatedAtUtc,
  }) {
    final nowUtc = updatedAtUtc ?? DateTime.now().toUtc();
    final activityDayUtc = DateTime.utc(
      activityLocalTime.year,
      activityLocalTime.month,
      activityLocalTime.day,
    );
    final todayIso = PaydayDateUtils.toIsoDate(activityLocalTime);
    final activityWeekKey = isoWeekKey(activityLocalTime);

    if (current.lastLoggedDate == null) {
      final nextLongest = math.max(current.longestStreak, 1);
      final freezes = current.lastFreezeResetWeek == activityWeekKey
          ? current.streakFreezesLeft
          : 1;
      return current.copyWith(
        currentStreak: 1,
        longestStreak: nextLongest,
        streakFreezesLeft: freezes,
        lastLoggedDate: todayIso,
        lastFreezeResetWeek: activityWeekKey,
        updatedAt: nowUtc,
      );
    }

    final previousDayLocal = PaydayDateUtils.parseIsoDate(current.lastLoggedDate!);
    final previousDayUtc = DateTime.utc(
      previousDayLocal.year,
      previousDayLocal.month,
      previousDayLocal.day,
    );
    final dayGap = activityDayUtc.difference(previousDayUtc).inDays;

    // Backdated receipt earlier than lastLoggedDate: preserve current state untouched
    if (dayGap < 0) {
      return current;
    }

    // Replenish 1 weekly freeze if entering a new ISO week
    var freezesLeft = current.streakFreezesLeft;
    var freezeWeekKey = current.lastFreezeResetWeek;
    if (freezeWeekKey != activityWeekKey) {
      freezesLeft = 1;
      freezeWeekKey = activityWeekKey;
    }

    // Same local calendar day: idempotent streak count
    if (dayGap == 0) {
      return current.copyWith(
        streakFreezesLeft: freezesLeft,
        lastFreezeResetWeek: freezeWeekKey,
        updatedAt: nowUtc,
      );
    }

    int nextStreak;
    if (dayGap == 1) {
      nextStreak = current.currentStreak + 1;
    } else if (dayGap == 2 && freezesLeft > 0) {
      freezesLeft -= 1;
      nextStreak = current.currentStreak + 1;
    } else {
      nextStreak = 1;
    }

    final nextLongest = math.max(current.longestStreak, nextStreak);
    return current.copyWith(
      currentStreak: nextStreak,
      longestStreak: nextLongest,
      streakFreezesLeft: freezesLeft,
      lastLoggedDate: todayIso,
      lastFreezeResetWeek: freezeWeekKey,
      updatedAt: nowUtc,
    );
  }
}
