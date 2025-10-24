import 'package:shared_preferences/shared_preferences.dart';

class UserStatsManager {
  static const String _prayerCountKey = 'prayer_count';
  static const String _dhikrCountKey = 'dhikr_count';
  static const String _articleCountKey = 'article_count';
  static const String _bookmarkCountKey = 'bookmark_count';
  static const String _streakDaysKey = 'streak_days';
  static const String _lastActivityKey = 'last_activity_date';

  // Get stats
  static Future<Map<String, int>> getUserStats() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'prayerCount': prefs.getInt(_prayerCountKey) ?? 0,
      'dhikrCount': prefs.getInt(_dhikrCountKey) ?? 0,
      'articleCount': prefs.getInt(_articleCountKey) ?? 0,
      'bookmarkCount': prefs.getInt(_bookmarkCountKey) ?? 0,
      'streakDays': prefs.getInt(_streakDaysKey) ?? 0,
    };
  }

  // Prayer tracking
  static Future<void> incrementPrayerCount() async {
    final prefs = await SharedPreferences.getInstance();
    final currentCount = prefs.getInt(_prayerCountKey) ?? 0;
    await prefs.setInt(_prayerCountKey, currentCount + 1);
    await _updateLastActivity();
  }

  // Dhikr tracking
  static Future<void> incrementDhikrCount() async {
    final prefs = await SharedPreferences.getInstance();
    final currentCount = prefs.getInt(_dhikrCountKey) ?? 0;
    await prefs.setInt(_dhikrCountKey, currentCount + 1);
    await _updateLastActivity();
  }

  // Article tracking
  static Future<void> incrementArticleCount() async {
    final prefs = await SharedPreferences.getInstance();
    final currentCount = prefs.getInt(_articleCountKey) ?? 0;
    await prefs.setInt(_articleCountKey, currentCount + 1);
    await _updateLastActivity();
  }

  // Bookmark tracking
  static Future<void> updateBookmarkCount(int count) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_bookmarkCountKey, count);
  }

  // Streak tracking
  static Future<void> _updateLastActivity() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateTime.now().toLocal();
    final lastActivityStr = prefs.getString(_lastActivityKey);
    
    if (lastActivityStr != null) {
      final lastActivity = DateTime.parse(lastActivityStr).toLocal();
      final difference = today.difference(lastActivity).inDays;
      
      if (difference == 1) {
        // Increment streak if activity was yesterday
        final currentStreak = prefs.getInt(_streakDaysKey) ?? 0;
        await prefs.setInt(_streakDaysKey, currentStreak + 1);
      } else if (difference > 1) {
        // Reset streak if more than a day has passed
        await prefs.setInt(_streakDaysKey, 1);
      }
    } else {
      // First activity
      await prefs.setInt(_streakDaysKey, 1);
    }

    // Update last activity date
    await prefs.setString(_lastActivityKey, today.toIso8601String());
  }

  // Reset all stats (for testing or user request)
  static Future<void> resetAllStats() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prayerCountKey);
    await prefs.remove(_dhikrCountKey);
    await prefs.remove(_articleCountKey);
    await prefs.remove(_bookmarkCountKey);
    await prefs.remove(_streakDaysKey);
    await prefs.remove(_lastActivityKey);
  }
}