import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ThemeProvider extends ChangeNotifier {
  static const String _darkModeKey = 'dark_mode';
  bool _isDark = false;

  ThemeProvider() {
    // Load persisted theme on creation (non-blocking). If callers need
    // to await theme loading, they can call [loadTheme] explicitly.
    loadTheme();
  }

  bool get isDark => _isDark;

  // Public API so callers outside this library (e.g. main.dart) can await it.
  Future<void> loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    _isDark = prefs.getBool(_darkModeKey) ?? false;
    notifyListeners();
  }

  Future<void> toggleTheme() async {
    _isDark = !_isDark;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_darkModeKey, _isDark);
    notifyListeners();
  }

  Future<void> setDarkMode(bool value) async {
    if (_isDark != value) {
      _isDark = value;
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_darkModeKey, _isDark);
      notifyListeners();
    }
  }

  ThemeData get currentTheme => _isDark ? darkTheme : lightTheme;

  static final ThemeData lightTheme = ThemeData(
    brightness: Brightness.light,
    primarySwatch: Colors.teal,
    scaffoldBackgroundColor: const Color(0xFFF0FDF4),
    appBarTheme: const AppBarTheme(
      backgroundColor: Colors.white,
      elevation: 0,
      iconTheme: IconThemeData(color: Color(0xFF1F2937)),
      titleTextStyle: TextStyle(
        color: Color(0xFF1F2937),
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    colorScheme: ColorScheme.light(
      primary: const Color(0xFF059669),
      secondary: const Color(0xFF10B981),
  surface: const Color(0xFFF0FDF4),
      error: Colors.red.shade700,
      onPrimary: Colors.white,
      onSecondary: Colors.white,
  onSurface: const Color(0xFF1F2937),
      onError: Colors.white,
    ),
  );

  static final ThemeData darkTheme = ThemeData(
    brightness: Brightness.dark,
    primarySwatch: Colors.teal,
    scaffoldBackgroundColor: const Color(0xFF111827),
    appBarTheme: const AppBarTheme(
      backgroundColor: Color(0xFF111827),
      elevation: 0,
      iconTheme: IconThemeData(color: Colors.white),
      titleTextStyle: TextStyle(
        color: Colors.white,
        fontSize: 20,
        fontWeight: FontWeight.bold,
      ),
    ),
    colorScheme: ColorScheme.dark(
      primary: const Color(0xFF34D399),
      secondary: const Color(0xFF10B981),
  surface: const Color(0xFF1F2937),
      error: Colors.red.shade300,
      onPrimary: const Color(0xFF111827),
      onSecondary: Colors.white,
  onSurface: Colors.white,
      onError: const Color(0xFF111827),
    ),
  );
}