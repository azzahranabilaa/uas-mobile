import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'providers/theme_provider.dart';
import 'providers/language_provider.dart';
import 'services/auth_service.dart';
import 'screens/splash_screen.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/quran_screen.dart';
import 'screens/doa_screen.dart';
import 'screens/kiblat_screen.dart';
import 'screens/article_screen.dart';
import 'screens/enhanced_profile_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await initializeDateFormatting('id_ID');
  Intl.defaultLocale = 'id_ID';

  // PrayerApiService.initializeDio();

  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  final themeProvider = ThemeProvider();
  await themeProvider.loadTheme();

  final languageProvider = LanguageProvider();
  await languageProvider.loadLanguage();

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: themeProvider),
        ChangeNotifierProvider.value(value: languageProvider),
      ],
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
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [
            Locale('id', 'ID'),
            Locale('en', 'US'),
          ],
          theme: themeProvider.currentTheme,
          // ✅ FIX ZOOM ISSUE - TAMBAHAN INI
          builder: (context, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(1.0),
              ),
              child: child!,
            );
          },
          home: const SplashScreen(),
        );
      },
    );
  }
}

class MainScreen extends StatefulWidget {
  final bool isDark;
  const MainScreen({super.key, this.isDark = false});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;
  late bool _isDark;
  bool _isGuest = false;
  bool _showBanner = true;

  @override
  void initState() {
    super.initState();
    final themeProvider = Provider.of<ThemeProvider>(context, listen: false);
    _isDark = themeProvider.isDark;
    _checkGuestStatus();
  }

  Future<void> _checkGuestStatus() async {
    final isGuest = await AuthService.isGuest();
    setState(() {
      _isGuest = isGuest;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final lang = Provider.of<LanguageProvider>(context);
    _isDark = themeProvider.isDark;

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
            onPressed: () {
              themeProvider.setDarkMode(!_isDark);
            },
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
      body: Column(
        children: [
          if (_isGuest && _showBanner)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isDark 
                    ? [const Color(0xFF1F2937), const Color(0xFF374151)]
                    : [const Color(0xFFFEF3C7), const Color(0xFFFDE68A)],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: _isDark 
                        ? const Color(0xFFFBBF24).withOpacity(0.2)
                        : Colors.white.withOpacity(0.7),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(
                      Icons.info_outline,
                      color: _isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          lang.t('Mode Guest'),
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                            color: _isDark ? const Color(0xFFFBBF24) : const Color(0xFF92400E),
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lang.t('Login untuk sinkronisasi data & akses penuh'),
                          style: TextStyle(
                            fontSize: 11,
                            color: _isDark ? Colors.grey[400] : const Color(0xFF78350F),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const LoginScreen()),
                      );
                    },
                    style: TextButton.styleFrom(
                      backgroundColor: _isDark 
                        ? const Color(0xFFFBBF24)
                        : const Color(0xFF059669),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(
                      lang.login,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _isDark ? const Color(0xFF1F2937) : Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(
                      Icons.close,
                      size: 18,
                      color: _isDark ? Colors.grey[500] : const Color(0xFF92400E),
                    ),
                    onPressed: () {
                      setState(() {
                        _showBanner = false;
                      });
                    },
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ),
          
          Expanded(
            child: IndexedStack(
              index: _currentIndex,
              children: [
                HomeScreen(isDark: _isDark),
                QuranScreen(isDark: _isDark),
                DoaScreen(isDark: _isDark),
                KiblatScreen(isDark: _isDark),
                ArticleScreen(isDark: _isDark),
                EnhancedProfileScreen(
                  isDark: _isDark,
                  onThemeChanged: (bool value) {
                    themeProvider.setDarkMode(value);
                  },
                ),
              ],
            ),
          ),
        ],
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
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(Icons.home_rounded, lang.home, 0),
                _buildNavItem(Icons.menu_book_rounded, lang.quran, 1),
                _buildNavItem(Icons.favorite_rounded, lang.doa, 2),
                _buildNavItem(Icons.explore_rounded, lang.kiblat, 3),
                _buildNavItem(Icons.article_rounded, lang.article, 4),
                _buildNavItem(Icons.person_rounded, lang.profile, 5),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(IconData icon, String label, int index) {
    bool isActive = _currentIndex == index;
    return Expanded(
      child: InkWell(
        onTap: () {
          setState(() {
            _currentIndex = index;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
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
        ),
      ),
    );
  }
}