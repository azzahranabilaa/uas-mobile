import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import 'settings/notification_settings_screen.dart';
import 'settings/theme_settings_screen.dart';
import 'settings/about_screen.dart';
import 'bookmark_screen.dart';
import 'faq_screen.dart';
import '../widgets/logout_dialog.dart';
import '../widgets/Language_Selector.dart';
import '../services/auth_service.dart';
import '../services/user_stats_manager.dart';
import 'login_screen.dart';

class ProfileScreen extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  const ProfileScreen({
    super.key,
    this.isDark = false,
    required this.onThemeChanged,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  String _username = 'User';
  String _email = 'user@mysoul.com';
  bool _isLoading = true;
  bool _isGuest = false;
  
  int _surahRead = 0;
  int _dhikrCount = 0;
  int _favoriteDua = 0;
  int _streakDays = 0;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _loadStats();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await AuthService.getUserData();
      final isGuest = await AuthService.isGuest();
      
      if (mounted) {
        setState(() {
          _username = userData['username'] ?? 'User';
          _email = userData['email'] ?? 'user@mysoul.com';
          _isGuest = isGuest;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _username = 'User';
          _email = 'user@mysoul.com';
          _isGuest = false;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadStats() async {
    final stats = await UserStatsManager.getUserStats();
    if (mounted) {
      setState(() {
        _surahRead = stats['prayerCount'] ?? 0;
        _dhikrCount = stats['dhikrCount'] ?? 0;
        _favoriteDua = stats['bookmarkCount'] ?? 0;
        _streakDays = stats['streakDays'] ?? 0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // GUEST INFO BANNER
          if (_isGuest && !_isLoading)
            Container(
              margin: const EdgeInsets.only(bottom: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: widget.isDark
                      ? [const Color(0xFF7C3AED), const Color(0xFF9333EA)]
                      : [const Color(0xFFF3E8FF), const Color(0xFFE9D5FF)],
                ),
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.1 * 255).round()),
                    blurRadius: 10,
                  ),
                ],
              ),
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? Colors.white.withOpacity(0.2)
                          : const Color(0xFF7C3AED).withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      Icons.account_circle_outlined,
                      size: 32,
                      color: widget.isDark ? Colors.white : const Color(0xFF7C3AED),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  Text(
                    lang.t('Mode Guest'),
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: widget.isDark ? Colors.white : const Color(0xFF6B21A8),
                    ),
                  ),
                  
                  const SizedBox(height: 8),
                  Text(
                    lang.t('Anda sedang menggunakan MySoul sebagai guest. Login untuk menyimpan progress dan sinkronisasi data ke cloud.'),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.5,
                      color: widget.isDark ? Colors.white70 : const Color(0xFF7C3AED),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const LoginScreen()),
                        );
                      },
                      icon: const Icon(Icons.login, size: 18),
                      label: Text(
                        lang.t('Login Sekarang'),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.isDark
                            ? Colors.white
                            : const Color(0xFF7C3AED),
                        foregroundColor: widget.isDark
                            ? const Color(0xFF7C3AED)
                            : Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 0,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 14,
                        color: widget.isDark ? Colors.white60 : const Color(0xFF9333EA),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        lang.t('Data guest tidak tersimpan permanen'),
                        style: TextStyle(
                          fontSize: 11,
                          color: widget.isDark ? Colors.white60 : const Color(0xFF9333EA),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

          // PROFILE HEADER
          Container(
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.05 * 255).round()),
                  blurRadius: 10,
                ),
              ],
            ),
            padding: const EdgeInsets.all(24),
            child: _isLoading
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child: CircularProgressIndicator(),
                    ),
                  )
                : Column(
                    children: [
                      Container(
                        width: 80,
                        height: 80,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: _isGuest
                                ? [Colors.grey[400]!, Colors.grey[600]!]
                                : [const Color(0xFF10B981), const Color(0xFF14B8A6)],
                          ),
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: _isGuest
                              ? const Icon(
                                  Icons.person_outline,
                                  color: Colors.white,
                                  size: 40,
                                )
                              : Text(
                                  _username.isNotEmpty ? _username[0].toUpperCase() : 'U',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 32,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _isGuest ? 'Guest User' : _username,
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _isGuest ? lang.t('Belum login') : _email,
                        style: TextStyle(
                          fontSize: 13,
                          color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _isGuest
                              ? (widget.isDark
                                  ? Colors.grey[800]
                                  : Colors.grey[200])
                              : (widget.isDark
                                  ? const Color(0xFF059669).withAlpha((0.2 * 255).round())
                                  : const Color(0xFFD1FAE5)),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _isGuest 
                            ? lang.t('Mode Guest')
                            : 'Bergabung sejak Januari 2025',
                          style: TextStyle(
                            fontSize: 11,
                            color: _isGuest
                                ? (widget.isDark ? Colors.grey[400] : Colors.grey[700])
                                : (widget.isDark
                                    ? const Color(0xFF34D399)
                                    : const Color(0xFF059669)),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),

          const SizedBox(height: 20),

          // STATISTIK (FIXED OVERFLOW)
          Opacity(
            opacity: _isGuest ? 0.5 : 1.0,
            child: AbsorbPointer(
              absorbing: _isGuest,
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          lang,
                          _isGuest ? '-' : '$_surahRead',
                          'Surah Dibaca',
                          Icons.menu_book_rounded,
                          widget.isDark ? const Color(0xFF7C3AED) : const Color(0xFFEDE9FE),
                          widget.isDark ? const Color(0xFFE9D5FF) : const Color(0xFF7C3AED),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          lang,
                          _isGuest ? '-' : '$_dhikrCount',
                          'Dzikir',
                          Icons.favorite_rounded,
                          widget.isDark ? const Color(0xFFE11D48) : const Color(0xFFFFE4E6),
                          widget.isDark ? const Color(0xFFFCE7F3) : const Color(0xFFE11D48),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildStatCard(
                          lang,
                          _isGuest ? '-' : '$_favoriteDua',
                          'Doa Favorit',
                          Icons.bookmark_rounded,
                          widget.isDark ? const Color(0xFF0891B2) : const Color(0xFFCCFBF1),
                          widget.isDark ? const Color(0xFF99F6E4) : const Color(0xFF0891B2),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildStatCard(
                          lang,
                          _isGuest ? '-' : '$_streakDays',
                          'Hari Streak',
                          Icons.local_fire_department_rounded,
                          widget.isDark ? const Color(0xFFEA580C) : const Color(0xFFFED7AA),
                          widget.isDark ? const Color(0xFFFED7AA) : const Color(0xFFEA580C),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          // MENU UTAMA
          Container(
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.05 * 255).round()),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              children: [
                _buildMenuItem(
                  lang,
                  Icons.notifications_outlined,
                  'Pengaturan Notifikasi',
                  'Atur pengingat sholat & dzikir',
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => NotificationSettingsScreen(isDark: widget.isDark),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _buildMenuItem(
                  lang,
                  Icons.palette_outlined,
                  'Tema & Tampilan',
                  'Ubah tema dan warna aplikasi',
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => ThemeSettingsScreen(
                          isDark: widget.isDark,
                          onThemeChanged: widget.onThemeChanged,
                        ),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _buildMenuItemWithWidget(
                  lang,
                  Icons.language_outlined,
                  'Bahasa',
                  LanguageSelector(
                    onChanged: (code) async {
                      if (mounted) {
                        setState(() {});
                      }
                    },
                  ),
                ),
                const Divider(height: 1),
                _buildMenuItem(
                  lang,
                  Icons.bookmark_outline,
                  'Bookmark Saya',
                  _isGuest ? 'Login untuk menyimpan bookmark' : 'Lihat ayat & doa yang disimpan',
                  _isGuest
                      ? null
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => BookmarkScreen(isDark: widget.isDark),
                            ),
                          );
                        },
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // MENU TAMBAHAN
          Container(
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.05 * 255).round()),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              children: [
                _buildMenuItem(
                  lang,
                  Icons.share_outlined,
                  'Bagikan Aplikasi',
                  'Ajak teman menggunakan MySoul',
                  () {},
                ),
                const Divider(height: 1),
                _buildMenuItem(
                  lang,
                  Icons.star_outline,
                  'Beri Rating',
                  'Bantu kami dengan rating 5 bintang',
                  () async {
                    final url = 'https://play.google.com/store/apps/details?id=com.mysoul.app';
                    final messenger = ScaffoldMessenger.of(context);
                    final launched = await launchUrl(Uri.parse(url));
                    if (!launched && mounted) {
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Tidak dapat membuka Play Store')),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                _buildMenuItem(
                  lang,
                  Icons.info_outline,
                  'Tentang MySoul',
                  'Versi 1.0.0',
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => AboutScreen(isDark: widget.isDark),
                      ),
                    );
                  },
                ),
                const Divider(height: 1),
                _buildMenuItem(
                  lang,
                  Icons.help_outline,
                  'Bantuan & FAQ',
                  'Pusat bantuan pengguna',
                  () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => FAQScreen(isDark: widget.isDark),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // LOGOUT BUTTON
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                LogoutDialog.showSimpleDialog(context, widget.isDark);
              },
              icon: const Icon(Icons.logout),
              label: Text(
                _isGuest 
                  ? lang.t('Keluar dari Guest Mode')
                  : lang.t('Keluar'),
              ),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                foregroundColor: Colors.red,
                side: const BorderSide(color: Colors.red),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),

          const SizedBox(height: 20),

          // FOOTER
          Text(
            'MySoul v1.0.0',
            style: TextStyle(
              fontSize: 12,
              color: widget.isDark ? Colors.grey[600] : Colors.grey[400],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '© 2025 MySoul. Made with ❤️',
            style: TextStyle(
              fontSize: 11,
              color: widget.isDark ? Colors.grey[600] : Colors.grey[400],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ FIXED STAT CARD - Reduced padding to prevent overflow
  Widget _buildStatCard(
    LanguageProvider lang,
    String value,
    String label,
    IconData icon,
    Color bgColor,
    Color iconColor,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(12), // ✅ REDUCED from 16 to 12
      child: Column(
        mainAxisSize: MainAxisSize.min, // ✅ ADDED to prevent overflow
        children: [
          Icon(icon, color: iconColor, size: 22), // ✅ REDUCED from 24 to 22
          const SizedBox(height: 6), // ✅ REDUCED from 8 to 6
          Text(
            value,
            style: TextStyle(
              fontSize: 22, // ✅ REDUCED from 24 to 22
              fontWeight: FontWeight.bold,
              color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 2), // ✅ REDUCED from 4 to 2
          Text(
            lang.t(label),
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10, // ✅ REDUCED from 11 to 10
              color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            maxLines: 1, // ✅ ADDED to prevent text overflow
            overflow: TextOverflow.ellipsis, // ✅ ADDED
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    LanguageProvider lang,
    IconData icon,
    String title,
    String subtitle,
    VoidCallback? onTap,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: onTap == null
            ? (widget.isDark ? Colors.grey[700] : Colors.grey[400])
            : (widget.isDark ? Colors.white70 : Colors.black87),
      ),
      title: Text(
        lang.t(title),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: onTap == null
              ? (widget.isDark ? Colors.grey[600] : Colors.grey[400])
              : (widget.isDark ? Colors.white : const Color(0xFF1F2937)),
        ),
      ),
      subtitle: Text(
        lang.t(subtitle),
        style: TextStyle(
          fontSize: 12,
          color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: onTap == null
            ? (widget.isDark ? Colors.grey[800] : Colors.grey[300])
            : (widget.isDark ? Colors.grey[600] : Colors.grey[400]),
      ),
      onTap: onTap,
    );
  }

  Widget _buildMenuItemWithWidget(
    LanguageProvider lang,
    IconData icon,
    String title,
    Widget trailingWidget,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: widget.isDark ? Colors.white70 : Colors.black87,
      ),
      title: Text(
        lang.t(title),
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
        ),
      ),
      subtitle: SizedBox(
        height: 40,
        child: trailingWidget,
      ),
    );
  }
}