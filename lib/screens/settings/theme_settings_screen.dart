import 'package:flutter/material.dart';

class ThemeSettingsScreen extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  const ThemeSettingsScreen({
    super.key,
    required this.isDark,
    required this.onThemeChanged,
  });

  @override
  State<ThemeSettingsScreen> createState() => _ThemeSettingsScreenState();
}

class _ThemeSettingsScreenState extends State<ThemeSettingsScreen> {
  late bool _isDark;

  @override
  void initState() {
    super.initState();
    _isDark = widget.isDark;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengaturan Tema'),
        backgroundColor: _isDark ? const Color(0xFF1F2937) : Colors.white,
      ),
      body: ListView(
        children: [
          SwitchListTile(
            title: const Text('Mode Gelap'),
            subtitle: const Text('Menggunakan tema gelap untuk aplikasi'),
            value: _isDark,
            onChanged: (bool value) {
              setState(() {
                _isDark = value;
              });
              widget.onThemeChanged(value);
            },
          ),
          const Divider(),
          ListTile(
            title: const Text('Tema Warna'),
            subtitle: const Text('Warna utama aplikasi'),
            trailing: Container(
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                shape: BoxShape.circle,
              ),
            ),
            onTap: () {
              // TODO: Implement color theme picker
            },
          ),
        ],
      ),
    );
  }
}