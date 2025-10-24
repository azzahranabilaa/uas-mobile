import 'package:flutter/material.dart';

class NotificationSettings {
  final bool prayerNotifications;
  final bool dhikrNotifications;
  final TimeOfDay morningTime;
  final TimeOfDay eveningTime;

  const NotificationSettings({
    required this.prayerNotifications,
    required this.dhikrNotifications,
    required this.morningTime,
    required this.eveningTime,
  });

  factory NotificationSettings.defaults() {
    return const NotificationSettings(
      prayerNotifications: true,
      dhikrNotifications: true,
      morningTime: TimeOfDay(hour: 5, minute: 0),
      eveningTime: TimeOfDay(hour: 18, minute: 0),
    );
  }
}

class TimePreference {
  final int hour;
  final int minute;

  const TimePreference(this.hour, this.minute);

  TimeOfDay toTimeOfDay() => TimeOfDay(hour: hour, minute: minute);
  
  String format() => '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
}