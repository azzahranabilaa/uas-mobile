import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'screens/quran_screen.dart';
import 'screens/doa_screen.dart';
import 'screens/kiblat_screen.dart';
import 'screens/article_screen.dart';
import 'screens/profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize locale data for Indonesian (used by DateFormat in HomeScreen)
  await initializeDateFormatting('id_ID');
  Intl.defaultLocale = 'id_ID';

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final themeProvider = ThemeProvider();
  // If you want to wait for persisted theme to be loaded before runApp,
  // call the public loadTheme() method.
  await themeProvider.loadTheme();

  runApp(
    ChangeNotifierProvider.value(
      value: themeProvider,
      child: const MySoulApp(),
    ),
  );
}

class MySoulApp extends StatelessWidget {
  const MySoulApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp(
          title: 'MySoul',
          debugShowCheckedModeBanner: false,
          localizationsDelegates: [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('id', 'ID'),
            Locale('en', 'US'),
          ],
          theme: themeProvider.currentTheme,
          home: MainScreen(isDark: themeProvider.isDark),
        );
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  final bool isDark;
  const MainScreen({super.key, required this.isDark});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late bool _isDark;

  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _isDark = widget.isDark;
    // initialize pages using current theme
    _pages = [
      HomeScreen(isDark: _isDark),
      QuranScreen(isDark: _isDark),
      DoaScreen(isDark: _isDark),
      KiblatScreen(isDark: _isDark),
      ArticleScreen(isDark: _isDark),
      ProfileScreen(
        isDark: _isDark,
        onThemeChanged: (bool value) {
          setState(() {
            _isDark = value;
          });
          // persist theme change via provider as well
          final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
          themeProvider.setDarkMode(value);
        },
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _isDark ? const Color(0xFF111827) : const Color(0xFFF0FDF4),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: _isDark ? const Color(0xFF111827) : Colors.white,
        title: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF10B981), Color(0xFF14B8A6)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.nightlight_round, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            Text(
              'MySoul',
              style: TextStyle(
                color: _isDark ? Colors.white : const Color(0xFF1F2937),
                fontWeight: FontWeight.bold,
                fontSize: 20,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isDark ? Icons.wb_sunny : Icons.nightlight_round,
              color: _isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            onPressed: () => setState(() => _isDark = !_isDark),
          ),
          IconButton(
            icon: Icon(
              Icons.notifications_outlined,
              color: _isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            onPressed: () {},
          ),
        ],
      ),
      body: IndexedStack(
        index: _currentIndex,
        children: _pages.map((page) {
          if (page is HomeScreen) {
            return HomeScreen(isDark: _isDark);
          }
          if (page is QuranScreen) {
            return QuranScreen(isDark: _isDark);
          }
          if (page is DoaScreen) {
            return DoaScreen(isDark: _isDark);
          }
          if (page is KiblatScreen) {
            return KiblatScreen(isDark: _isDark);
          }
          if (page is ArticleScreen) {
            return ArticleScreen(isDark: _isDark);
          }
          if (page is ProfileScreen) {
            return ProfileScreen(
              isDark: _isDark,
              onThemeChanged: (bool isDark) {
                setState(() {
                  _isDark = isDark;
                });
              },
            );
          }
          return page;
        }).toList(),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: _isDark ? const Color(0xFF111827) : Colors.white,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withAlpha((0.1 * 255).round()),
              blurRadius: 10,
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home_rounded, 'Home', 0),
                _buildNavItem(Icons.menu_book_rounded, 'Qur\'an', 1),
                _buildNavItem(Icons.favorite_rounded, 'Doa', 2),
                _buildNavItem(Icons.explore_rounded, 'Kiblat', 3),
                _buildNavItem(Icons.article_rounded, 'Artikel', 4),
                _buildNavItem(Icons.person_rounded, 'Profil', 5),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isActive = _currentIndex == index;
    return InkWell(
      onTap: () => setState(() => _currentIndex = index),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: isActive
                ? (_isDark ? const Color(0xFF34D399) : const Color(0xFF059669))
                : (_isDark ? Colors.grey[600] : Colors.grey[400]),
            size: 22,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              color: isActive
                  ? (_isDark ? const Color(0xFF34D399) : const Color(0xFF059669))
                  : (_isDark ? Colors.grey[600] : Colors.grey[500]),
              fontWeight: isActive ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}