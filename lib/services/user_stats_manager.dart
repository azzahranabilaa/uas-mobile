import 'package:shared_preferences/shared_preferences.dart';

class UserStatsManager {
  static const String _prayerCountKey = 'prayer_count';
  static const String _dhikrCountKey = 'dhikr_count';
  static const String _articleCountKey = 'article_count';
  static const String _bookmarkCountKey = 'bookmark_count';
  static const String _streakDaysKey = 'streak_days';
  static const String _lastActivityKey = 'last_activity_date';

  // NEW: language preference key
  static const String _languageKey = 'preferred_language';

  // NEW: supported languages (code -> display name)
  // Tambahkan / edit daftar ini sesuai kebutuhan aplikasi
  static final List<Map<String, String>> supportedLanguages = [
    {'code': 'en', 'name': 'English'},
    {'code': 'id', 'name': 'Bahasa Indonesia'},
    {'code': 'ar', 'name': 'العربية'},
    {'code': 'es', 'name': 'Español'},
    {'code': 'fr', 'name': 'Français'},
    {'code': 'de', 'name': 'Deutsch'},
    {'code': 'zh', 'name': '中文'},
    {'code': 'hi', 'name': 'हिन्दी'},
    {'code': 'pt', 'name': 'Português'},
    {'code': 'ru', 'name': 'Русский'},
    {'code': 'ja', 'name': '日本語'},
    {'code': 'tr', 'name': 'Türkçe'},
    {'code': 'ms', 'name': 'Bahasa Melayu'},
  ];

  // Get stats
  static Future<Map<String, int>> getUserStats() async {
    final prefs = await SharedPreferences.getInstance();
    return {
      'prayerCount': prefs.getInt(_prayerCountKey) ?? 0,
      'dhikrCount': prefs.getInt(_dhikrCountKey) ?? 0,
      'articleCount': prefs.getInt(_articleCountKey) ?? 0,
      'bookmarkCount': prefs.getInt(_bookmarkCountKey) ?? 0,
      'streakDays': prefs.getInt(_streakDaysKey) ?? 0,
      // NEW: bahasa tidak termasuk di map int, tapi bisa diambil terpisah via getPreferredLanguage
    };
  }

  // NEW: ambil bahasa pilihan (kode), null jika belum diset
  static Future<String?> getPreferredLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey);
  }

  // NEW: set bahasa pilihan (kode)
  static Future<void> setPreferredLanguage(String code) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, code);
  }

  // NEW: helper untuk mengambil daftar bahasa (sinkron)
  static List<Map<String, String>> getSupportedLanguages() {
    return supportedLanguages;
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
    // NEW: juga hapus bahasa saat reset penuh jika perlu
    await prefs.remove(_languageKey);
  }
}