// lib/screens/settings/notification_settings_screen.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NotificationSettingsScreen extends StatefulWidget {
  final bool isDark;

  const NotificationSettingsScreen({super.key, this.isDark = false});

  @override
  State<NotificationSettingsScreen> createState() => _NotificationSettingsScreenState();
}

class _NotificationSettingsScreenState extends State<NotificationSettingsScreen> {
  bool _prayerNotifications = true;
  bool _dhikrReminder = true;
  bool _duaReminder = false;
  bool _soundEnabled = true;
  bool _vibrationEnabled = true;

  TimeOfDay _morningTime = const TimeOfDay(hour: 6, minute: 0);
  TimeOfDay _eveningTime = const TimeOfDay(hour: 18, minute: 0);

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _prayerNotifications = prefs.getBool('prayer_notif') ?? true;
      _dhikrReminder = prefs.getBool('dhikr_reminder') ?? true;
      _duaReminder = prefs.getBool('dua_reminder') ?? false;
      _soundEnabled = prefs.getBool('sound_enabled') ?? true;
      _vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
    });
  }

  Future<void> _saveSettings() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('prayer_notif', _prayerNotifications);
    await prefs.setBool('dhikr_reminder', _dhikrReminder);
    await prefs.setBool('dua_reminder', _duaReminder);
    await prefs.setBool('sound_enabled', _soundEnabled);
    await prefs.setBool('vibration_enabled', _vibrationEnabled);
  }

  Future<void> _selectTime(bool isMorning) async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: isMorning ? _morningTime : _eveningTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            timePickerTheme: TimePickerThemeData(
              backgroundColor: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
              dialBackgroundColor: widget.isDark ? const Color(0xFF0F172A) : Colors.grey[100],
              hourMinuteTextColor: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        if (isMorning) {
          _morningTime = picked;
        } else {
          _eveningTime = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
        backgroundColor: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Pengaturan Notifikasi',
          style: TextStyle(
            color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: widget.isDark
                      ? [const Color(0xFF10B981), const Color(0xFF059669)]
                      : [const Color(0xFF34D399), const Color(0xFF10B981)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF10B981).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.notifications_active_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Pengingat Ibadah',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Atur pengingat untuk membantu ibadah Anda',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Pengingat Utama
            Text(
              'Pengingat Utama',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildSwitchTile(
                    icon: Icons.access_time_rounded,
                    title: 'Waktu Sholat',
                    subtitle: 'Pengingat 5 waktu sholat',
                    value: _prayerNotifications,
                    color: const Color(0xFF3B82F6),
                    onChanged: (value) {
                      setState(() => _prayerNotifications = value);
                      _saveSettings();
                    },
                  ),
                  Divider(height: 1, color: widget.isDark ? Colors.grey[800] : Colors.grey[200]),
                  _buildSwitchTile(
                    icon: Icons.favorite_rounded,
                    title: 'Dzikir Pagi & Petang',
                    subtitle: 'Pengingat dzikir rutin',
                    value: _dhikrReminder,
                    color: const Color(0xFFE11D48),
                    onChanged: (value) {
                      setState(() => _dhikrReminder = value);
                      _saveSettings();
                    },
                  ),
                  Divider(height: 1, color: widget.isDark ? Colors.grey[800] : Colors.grey[200]),
                  _buildSwitchTile(
                    icon: Icons.auto_awesome_rounded,
                    title: 'Doa Harian',
                    subtitle: 'Pengingat doa sehari-hari',
                    value: _duaReminder,
                    color: const Color(0xFF8B5CF6),
                    onChanged: (value) {
                      setState(() => _duaReminder = value);
                      _saveSettings();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Waktu Pengingat
            Text(
              'Waktu Pengingat',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildTimeTile(
                    icon: Icons.wb_sunny_rounded,
                    title: 'Dzikir Pagi',
                    subtitle: _morningTime.format(context),
                    color: const Color(0xFFFBBF24),
                    onTap: () => _selectTime(true),
                  ),
                  Divider(height: 1, color: widget.isDark ? Colors.grey[800] : Colors.grey[200]),
                  _buildTimeTile(
                    icon: Icons.nightlight_rounded,
                    title: 'Dzikir Petang',
                    subtitle: _eveningTime.format(context),
                    color: const Color(0xFF6366F1),
                    onTap: () => _selectTime(false),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Preferensi Notifikasi
            Text(
              'Preferensi Notifikasi',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 12),

            Container(
              decoration: BoxDecoration(
                color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  _buildSwitchTile(
                    icon: Icons.volume_up_rounded,
                    title: 'Suara Notifikasi',
                    subtitle: 'Mainkan suara adzan',
                    value: _soundEnabled,
                    color: const Color(0xFF10B981),
                    onChanged: (value) {
                      setState(() => _soundEnabled = value);
                      _saveSettings();
                    },
                  ),
                  Divider(height: 1, color: widget.isDark ? Colors.grey[800] : Colors.grey[200]),
                  _buildSwitchTile(
                    icon: Icons.vibration_rounded,
                    title: 'Getaran',
                    subtitle: 'Aktifkan getaran notifikasi',
                    value: _vibrationEnabled,
                    color: const Color(0xFFEF4444),
                    onChanged: (value) {
                      setState(() => _vibrationEnabled = value);
                      _saveSettings();
                    },
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Info Card
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: widget.isDark 
                    ? const Color(0xFF10B981).withOpacity(0.1)
                    : const Color(0xFFD1FAE5),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF10B981).withOpacity(0.3),
                  width: 1,
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline_rounded,
                    color: Color(0xFF10B981),
                    size: 24,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Pastikan notifikasi MySoul diizinkan di pengaturan sistem',
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.isDark ? Colors.grey[400] : const Color(0xFF065F46),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required bool value,
    required Color color,
    required ValueChanged<bool> onChanged,
  }) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                    color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeThumbColor: color,
          ),
        ],
      ),
    );
  }

  Widget _buildTimeTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                size: 16,
                color: widget.isDark ? Colors.grey[600] : Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }
}