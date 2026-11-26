import 'package:flutter_test/flutter_test.dart';
import 'package:sakuseru/domain/entities/app_settings_entity.dart';
import 'package:sakuseru/domain/services/streak_engine.dart';

void main() {
  group('StreakEngine', () {
    test('handles same-day idempotency, consecutive days, backdated receipts, freeze, and weekly reset',
        () {
      var state = AppSettingsEntity.initial(DateTime.utc(2026, 11, 23));

      // 1. First log: Monday 2026-11-23 (2026-W48)
      state = StreakEngine.registerActivity(
        current: state,
        activityLocalTime: DateTime(2026, 11, 23, 8, 30),
      );
      expect(state.currentStreak, 1);
      expect(state.longestStreak, 1);
      expect(state.lastLoggedDate, '2026-11-23');
      expect(state.streakFreezesLeft, 1);
      expect(state.lastFreezeResetWeek, '2026-W48');

      // 2. Same day second log -> idempotent
      state = StreakEngine.registerActivity(
        current: state,
        activityLocalTime: DateTime(2026, 11, 23, 20, 15),
      );
      expect(state.currentStreak, 1);

      // 3. Consecutive day (Tue 2026-11-24) -> 2
      state = StreakEngine.registerActivity(
        current: state,
        activityLocalTime: DateTime(2026, 11, 24, 12, 0),
      );
      expect(state.currentStreak, 2);
      expect(state.longestStreak, 2);
      expect(state.lastLoggedDate, '2026-11-24');

      // 4. Backdated receipt (2026-11-20) -> does not regress streak or lastLoggedDate
      state = StreakEngine.registerActivity(
        current: state,
        activityLocalTime: DateTime(2026, 11, 20, 19, 0),
      );
      expect(state.currentStreak, 2);
      expect(state.lastLoggedDate, '2026-11-24');

      // 5. Missed 1 day (skip Nov 25, log Thu Nov 26) -> consumes 1 freeze, streak becomes 3
      state = StreakEngine.registerActivity(
        current: state,
        activityLocalTime: DateTime(2026, 11, 26, 9, 0),
      );
      expect(state.currentStreak, 3);
      expect(state.longestStreak, 3);
      expect(state.streakFreezesLeft, 0);

      // 6. Missed another day in same week (skip Nov 27, log Sat Nov 28) with 0 freezes -> resets to 1
      state = StreakEngine.registerActivity(
        current: state,
        activityLocalTime: DateTime(2026, 11, 28, 10, 0),
      );
      expect(state.currentStreak, 1);
      expect(state.longestStreak, 3);
      expect(state.streakFreezesLeft, 0);

      // 7. Log Sun Nov 29 (streak 2), then Mon Nov 30 (new ISO week 2026-W49) -> replenishes freeze to 1
      state = StreakEngine.registerActivity(
        current: state,
        activityLocalTime: DateTime(2026, 11, 29, 10, 0),
      );
      expect(state.currentStreak, 2);
      expect(state.streakFreezesLeft, 0);

      state = StreakEngine.registerActivity(
        current: state,
        activityLocalTime: DateTime(2026, 11, 30, 10, 0),
      );
      expect(state.currentStreak, 3);
      expect(state.streakFreezesLeft, 1);
      expect(state.lastFreezeResetWeek, '2026-W49');
    });
  });
}
