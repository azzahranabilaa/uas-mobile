import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/material.dart';
import '../models/notification_settings.dart';

class SettingsManager {
  // Keys for SharedPreferences
  static const String _darkModeKey = 'dark_mode';
  static const String _languageKey = 'language';
  
  // Notification settings keys
  static const String _prayerNotificationsKey = 'prayer_notifications';
  static const String _dhikrNotificationsKey = 'dhikr_notifications';
  
  // Time settings keys
  static const String _morningHourKey = 'morning_hour';
  static const String _morningMinuteKey = 'morning_minute';
  static const String _eveningHourKey = 'evening_hour';
  static const String _eveningMinuteKey = 'evening_minute';

  // Theme settings
  static Future<bool> isDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_darkModeKey) ?? false;
  }

  static Future<void> setDarkMode(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, value);
  }

  // Language settings
  static Future<String> getLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_languageKey) ?? 'id';
  }

  static Future<void> setLanguage(String languageCode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_languageKey, languageCode);
  }

  // Notification settings
  static Future<NotificationSettings> getNotificationSettings() async {
    final prefs = await SharedPreferences.getInstance();
    return NotificationSettings(
      prayerNotifications: prefs.getBool(_prayerNotificationsKey) ?? true,
      dhikrNotifications: prefs.getBool(_dhikrNotificationsKey) ?? true,
      morningTime: TimeOfDay(
        hour: prefs.getInt(_morningHourKey) ?? 5,
        minute: prefs.getInt(_morningMinuteKey) ?? 0,
      ),
      eveningTime: TimeOfDay(
        hour: prefs.getInt(_eveningHourKey) ?? 18,
        minute: prefs.getInt(_eveningMinuteKey) ?? 0,
      ),
    );
  }

  static Future<void> saveNotificationSettings(NotificationSettings settings) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prayerNotificationsKey, settings.prayerNotifications);
    await prefs.setBool(_dhikrNotificationsKey, settings.dhikrNotifications);
    await prefs.setInt(_morningHourKey, settings.morningTime.hour);
    await prefs.setInt(_morningMinuteKey, settings.morningTime.minute);
    await prefs.setInt(_eveningHourKey, settings.eveningTime.hour);
    await prefs.setInt(_eveningMinuteKey, settings.eveningTime.minute);
  }

  // Reset all settings to default
  static Future<void> resetAllSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_darkModeKey);
    await prefs.remove(_languageKey);
    await prefs.remove(_prayerNotificationsKey);
    await prefs.remove(_dhikrNotificationsKey);
    await prefs.remove(_morningHourKey);
    await prefs.remove(_morningMinuteKey);
    await prefs.remove(_eveningHourKey);
    await prefs.remove(_eveningMinuteKey);
  }
}