// lib/screens/enhanced_profile_screen.dart
// ✅ FIXED VERSION - Overflow issue resolved

import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import '../services/auth_service.dart';
import '../services/user_stats_manager.dart';
import '../services/profile_api_service.dart';
import '../services/bookmark_manager.dart';
import '../widgets/logout_dialog.dart';
import 'login_screen.dart';
import 'settings/notification_settings_screen.dart';
import 'settings/theme_settings_screen.dart';
import 'settings/about_screen.dart';
import 'faq_screen.dart';
import 'bookmark_screen.dart';

class EnhancedProfileScreen extends StatefulWidget {
  final bool isDark;
  final ValueChanged<bool> onThemeChanged;

  const EnhancedProfileScreen({
    super.key,
    this.isDark = false,
    required this.onThemeChanged,
  });

  @override
  State<EnhancedProfileScreen> createState() => _EnhancedProfileScreenState();
}

class _EnhancedProfileScreenState extends State<EnhancedProfileScreen> with SingleTickerProviderStateMixin {
  String _username = 'User';
  String _email = 'user@mysoul.com';
  bool _isLoading = true;
  bool _isGuest = false;
  
  int _surahRead = 0;
  int _dhikrCount = 0;
  int _bookmarkCount = 0;
  int _streakDays = 0;

  Map<String, dynamic>? _randomHadith;
  Map<String, dynamic>? _hijriDate;
  bool _loadingApi = false;

  late AnimationController _animController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(parent: _animController, curve: Curves.easeIn);
    
    _loadUserData();
    _loadStats();
    _loadApiData();
    _animController.forward();
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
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
    try {
      final stats = await UserStatsManager.getUserStats();
      final bookmarkCount = await BookmarkManager.getBookmarkCount();
      
      if (mounted) {
        setState(() {
          _surahRead = stats['prayerCount'] ?? 0;
          _dhikrCount = stats['dhikrCount'] ?? 0;
          _bookmarkCount = bookmarkCount;
          _streakDays = stats['streakDays'] ?? 0;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _surahRead = 0;
          _dhikrCount = 0;
          _bookmarkCount = 0;
          _streakDays = 0;
        });
      }
    }
  }

  Future<void> _loadApiData() async {
    if (mounted) setState(() => _loadingApi = true);
    
    try {
      final hadith = await ProfileApiService.getRandomHadith();
      final hijri = await ProfileApiService.getHijriDate();
      
      if (mounted) {
        setState(() {
          _randomHadith = hadith;
          _hijriDate = hijri;
          _loadingApi = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _loadingApi = false);
    }
  }

  void _shareApp() {
    Share.share(
      'Yuk download MySoul! Aplikasi Al-Quran digital lengkap 🕌📖\n\nhttps://play.google.com/store/apps/details?id=com.mysoul.app',
      subject: 'MySoul - Aplikasi Muslim Terlengkap',
    );
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () async {
        await Future.wait([_loadUserData(), _loadStats(), _loadApiData()]);
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: Column(
            children: [
              // ✨ COMPACT HEADER
              _buildCompactHeader(),
              
              // ✨ HIJRI DATE CARD
              if (_hijriDate != null && !_loadingApi) ...[
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildHijriCard(),
                ),
              ],

              // ✨ HADITH CARD (MOVED TO TOP)
              if (_randomHadith != null && !_loadingApi) ...[
                const SizedBox(height: 16),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: _buildModernHadithCard(),
                ),
              ],

              // ✨ STATS GRID (SMALLER & BELOW HADITH)
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildCompactStatsGrid(),
              ),

              // ✨ QUICK ACTIONS (SMALLER & STYLED LIKE MENU)
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildCompactQuickActions(),
              ),

              // ✨ MENU SECTIONS
              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildMenuSection(),
              ),

              const SizedBox(height: 20),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: _buildLogoutButton(),
              ),

              const SizedBox(height: 16),
              _buildFooter(),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // ✨ COMPACT HEADER
  Widget _buildCompactHeader() {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: _isGuest
              ? (widget.isDark
                  ? [const Color(0xFF6B7280), const Color(0xFF4B5563)]
                  : [const Color(0xFF9CA3AF), const Color(0xFF6B7280)])
              : (widget.isDark
                  ? [const Color(0xFF7C3AED), const Color(0xFF9333EA)]
                  : [const Color(0xFF8B5CF6), const Color(0xFFA855F7)]),
        ),
      ),
      padding: const EdgeInsets.fromLTRB(20, 50, 20, 30),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                colors: _isGuest
                    ? [Colors.grey[400]!, Colors.grey[600]!]
                    : [Colors.white.withOpacity(0.8), Colors.white.withOpacity(0.4)],
              ),
            ),
            child: Container(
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
                    ? const Icon(Icons.person_outline, color: Colors.white, size: 40)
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
          ),

          const SizedBox(height: 12),

          Text(
            _isGuest ? 'Guest User' : _username,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 4),

          Text(
            _isGuest ? 'Belum login' : _email,
            style: TextStyle(
              color: Colors.white.withOpacity(0.9),
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  _isGuest ? Icons.person_outline : Icons.verified_user,
                  color: Colors.white,
                  size: 14,
                ),
                const SizedBox(width: 5),
                Text(
                  _isGuest ? 'Mode Guest' : 'Member Aktif',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          if (_isGuest) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: 160,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const LoginScreen()),
                  );
                },
                icon: const Icon(Icons.login, size: 16),
                label: const Text('Login Sekarang', style: TextStyle(fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: widget.isDark ? const Color(0xFF7C3AED) : const Color(0xFF8B5CF6),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ✨ HIJRI CARD
  Widget _buildHijriCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF10B981), Color(0xFF34D399)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF10B981).withOpacity(0.3),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.calendar_today, color: Colors.white, size: 24),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_hijriDate!['day']} ${_hijriDate!['month']} ${_hijriDate!['year']} H',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _hijriDate!['weekday'] ?? '',
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✨ HADITH CARD
  Widget _buildModernHadithCard() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.isDark
              ? [const Color(0xFF7C3AED), const Color(0xFF9333EA)]
              : [const Color(0xFFEDE9FE), const Color(0xFFE9D5FF)],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF7C3AED).withOpacity(0.2),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  Icons.auto_stories,
                  color: widget.isDark ? Colors.white : const Color(0xFF7C3AED),
                  size: 20,
                ),
              ),
              const SizedBox(width: 10),
              Text(
                'Hadits Hari Ini',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: widget.isDark ? Colors.white : const Color(0xFF6B21A8),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _randomHadith!['text'] ?? '',
            style: TextStyle(
              fontSize: 13,
              height: 1.6,
              color: widget.isDark ? Colors.white.withOpacity(0.95) : const Color(0xFF6B21A8),
              fontStyle: FontStyle.italic,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            '— ${_randomHadith!['narrator'] ?? 'Sahih Bukhari'}',
            style: TextStyle(
              fontSize: 11,
              color: widget.isDark ? Colors.white.withOpacity(0.8) : const Color(0xFF7C3AED),
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  // ✅ FIXED STATS GRID - 2x2 Layout (2 atas, 2 bawah)
  Widget _buildCompactStatsGrid() {
    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: 2, // ✅ Ubah jadi 2 kolom
      crossAxisSpacing: 12,
      mainAxisSpacing: 12,
      childAspectRatio: 1.1, // ✅ Lebih lebar dan pendek
      children: [
        _buildCompactStatCard(
          _isGuest ? '-' : '$_surahRead',
          'Surah Dibaca',
          Icons.menu_book_rounded,
          const Color(0xFF8B5CF6),
        ),
        _buildCompactStatCard(
          _isGuest ? '-' : '$_dhikrCount',
          'Dzikir',
          Icons.favorite_rounded,
          const Color(0xFFE11D48),
        ),
        _buildCompactStatCard(
          _isGuest ? '-' : '$_bookmarkCount',
          'Bookmark',
          Icons.bookmark_rounded,
          const Color(0xFF0891B2),
        ),
        _buildCompactStatCard(
          _isGuest ? '-' : '$_streakDays',
          'Hari Streak',
          Icons.local_fire_department_rounded,
          const Color(0xFFF59E0B),
        ),
      ],
    );
  }

  // ✅ STAT CARD - Lebih lega dengan 2x2 layout
  Widget _buildCompactStatCard(String value, String label, IconData icon, Color color) {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.15),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16), // ✅ Padding lebih besar karena card lebih lebar
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 24), // ✅ Icon lebih besar
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(
              fontSize: 24, // ✅ Angka lebih besar
              fontWeight: FontWeight.bold,
              color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12, // ✅ Text lebih besar dan jelas
              color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  // ✨ COMPACT QUICK ACTIONS (STYLED LIKE MENU)
  Widget _buildCompactQuickActions() {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildQuickActionItem(
            Icons.notifications_outlined,
            'Notifikasi',
            'Atur pengingat',
            const Color(0xFF3B82F6),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => NotificationSettingsScreen(isDark: widget.isDark))),
          ),
          _buildDivider(),
          _buildQuickActionItem(
            Icons.palette_outlined,
            'Tema',
            'Ubah tampilan',
            const Color(0xFF8B5CF6),
            () => Navigator.push(context, MaterialPageRoute(builder: (_) => ThemeSettingsScreen(isDark: widget.isDark, onThemeChanged: widget.onThemeChanged))),
          ),
          _buildDivider(),
          _buildQuickActionItem(
            Icons.bookmark_outline,
            'Bookmark',
            'Lihat simpanan',
            const Color(0xFF10B981),
            () {
              if (!_isGuest) Navigator.push(context, MaterialPageRoute(builder: (_) => BookmarkScreen(isDark: widget.isDark)));
            },
          ),
          _buildDivider(),
          _buildQuickActionItem(
            Icons.share_outlined,
            'Bagikan',
            'Share MySoul',
            const Color(0xFFF59E0B),
            _shareApp,
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActionItem(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: widget.isDark ? Colors.grey[600] : Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  // ✨ MENU SECTION
  Widget _buildMenuSection() {
    return Container(
      decoration: BoxDecoration(
        color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          _buildModernMenuItem(Icons.star_outline, 'Beri Rating', 'Rating 5 bintang', const Color(0xFFFBBF24), () async {
            final url = 'https://play.google.com/store/apps/details?id=com.mysoul.app';
            final uri = Uri.parse(url);
            if (await canLaunchUrl(uri)) await launchUrl(uri, mode: LaunchMode.externalApplication);
          }),
          _buildDivider(),
          _buildModernMenuItem(Icons.info_outline, 'Tentang MySoul', 'Versi 1.0.0', const Color(0xFF3B82F6), () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => AboutScreen(isDark: widget.isDark)));
          }),
          _buildDivider(),
          _buildModernMenuItem(Icons.help_outline, 'Bantuan & FAQ', 'Pusat bantuan', const Color(0xFF10B981), () {
            Navigator.push(context, MaterialPageRoute(builder: (_) => FAQScreen(isDark: widget.isDark)));
          }),
        ],
      ),
    );
  }

  Widget _buildModernMenuItem(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, color: color, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: TextStyle(
                        fontSize: 11,
                        color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_forward_ios_rounded, size: 14, color: widget.isDark ? Colors.grey[600] : Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() => Divider(height: 1, color: widget.isDark ? Colors.grey[800] : Colors.grey[200]);

  Widget _buildLogoutButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: () => LogoutDialog.showSimpleDialog(context, widget.isDark),
        icon: const Icon(Icons.logout, size: 18),
        label: Text(_isGuest ? 'Keluar dari Guest Mode' : 'Keluar', style: const TextStyle(fontSize: 14)),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red.withOpacity(0.1),
          foregroundColor: Colors.red,
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          elevation: 0,
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return Column(
      children: [
        Text(
          'MySoul v1.0.0',
          style: TextStyle(fontSize: 10, color: widget.isDark ? Colors.grey[600] : Colors.grey[400]),
        ),
        const SizedBox(height: 3),
        Text(
          '© 2025 MySoul. Made with ❤️',
          style: TextStyle(fontSize: 9, color: widget.isDark ? Colors.grey[600] : Colors.grey[400]),
        ),
      ],
    );
  }
}