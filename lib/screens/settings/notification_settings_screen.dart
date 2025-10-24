import 'package:flutter/material.dart';
import '../../services/settings_manager.dart';
import '../../models/notification_settings.dart';

class NotificationSettingsScreen extends StatefulWidget {
  final bool isDark;
  const NotificationSettingsScreen({super.key, this.isDark = false});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _prayerNotifications = true;
  bool _dhikrNotifications = true;
  TimeOfDay _morningTime = const TimeOfDay(hour: 5, minute: 0);
  TimeOfDay _eveningTime = const TimeOfDay(hour: 18, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final settings = await SettingsManager.getNotificationSettings();
    setState(() {
      _prayerNotifications = settings.prayerNotifications;
      _dhikrNotifications = settings.dhikrNotifications;
      _morningTime = settings.morningTime;
      _eveningTime = settings.eveningTime;
    });
  }

  Future<void> _saveSettings() async {
    await SettingsManager.saveNotificationSettings(
      NotificationSettings(
        prayerNotifications: _prayerNotifications,
        dhikrNotifications: _dhikrNotifications,
        morningTime: _morningTime,
        eveningTime: _eveningTime,
      ),
    );
  }

  Future<void> _selectTime(BuildContext context, bool isMorning) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isMorning ? _morningTime : _eveningTime,
    );
    if (picked != null) {
      setState(() {
        if (isMorning) {
          _morningTime = picked;
        } else {
          _eveningTime = picked;
        }
      });
      _saveSettings();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Notifikasi'),
        backgroundColor: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Pengingat Sholat'),
            subtitle: const Text('Notifikasi untuk waktu sholat'),
            value: _prayerNotifications,
            onChanged: (bool value) {
              setState(() {
                _prayerNotifications = value;
              });
              _saveSettings();
            },
          ),
          const Divider(),
          SwitchListTile(
            title: const Text('Pengingat Dzikir'),
            subtitle: const Text('Notifikasi untuk dzikir harian'),
            value: _dhikrNotifications,
            onChanged: (bool value) {
              setState(() {
                _dhikrNotifications = value;
              });
              _saveSettings();
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Waktu Dzikir Pagi'),
            subtitle: Text(_morningTime.format(context)),
            trailing: const Icon(Icons.access_time),
            onTap: () => _selectTime(context, true),
          ),
          const Divider(),
          ListTile(
            title: const Text('Waktu Dzikir Petang'),
            subtitle: Text(_eveningTime.format(context)),
            trailing: const Icon(Icons.access_time),
            onTap: () => _selectTime(context, false),
          ),
        ],
      ),
    );
  }
}