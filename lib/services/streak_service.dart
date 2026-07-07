import 'package:shared_preferences/shared_preferences.dart';

/// Manages daily streak logic using local persistence.
///
/// Streak rules:
/// - First ever open → streak = 1
/// - Same day as last open → no change
/// - Next day after last open → streak + 1
/// - More than 1 day gap → reset to 1
class StreakService {
  static const String _keyStreakCount = 'streak_count';
  static const String _keyLastOpened = 'last_opened_date';

  int _currentStreak = 0;

  int get currentStreak => _currentStreak;

  /// Initialize streak on app open. Returns the current streak count.
  Future<int> initializeStreak() async {
    final prefs = await SharedPreferences.getInstance();
    final storedStreak = prefs.getInt(_keyStreakCount) ?? 0;
    final lastOpenedStr = prefs.getString(_keyLastOpened);

    final today = _dateOnly(DateTime.now());

    if (lastOpenedStr == null) {
      // First time ever — start at 1
      _currentStreak = 1;
    } else {
      final lastOpened = DateTime.parse(lastOpenedStr);
      final difference = today.difference(lastOpened).inDays;

      if (difference == 0) {
        // Same day — keep current streak
        _currentStreak = storedStreak;
      } else if (difference == 1) {
        // Consecutive day — increment
        _currentStreak = storedStreak + 1;
      } else {
        // Missed a day — reset
        _currentStreak = 1;
      }
    }

    // Persist updated values
    await prefs.setInt(_keyStreakCount, _currentStreak);
    await prefs.setString(_keyLastOpened, today.toIso8601String());

    return _currentStreak;
  }

  /// Strips time components to get date-only comparison.
  DateTime _dateOnly(DateTime dt) {
    return DateTime(dt.year, dt.month, dt.day);
  }

  /// Returns the day-of-week index (0 = Mon, 6 = Sun) for today.
  int get todayWeekdayIndex => DateTime.now().weekday - 1;

  /// Returns streak progress as fraction of 7-day cycle (0.0 – 1.0).
  double get weekProgress => (_currentStreak % 7 == 0 ? 7 : _currentStreak % 7) / 7.0;
}
