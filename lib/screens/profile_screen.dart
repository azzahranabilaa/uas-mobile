import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'settings/notification_settings_screen.dart';
import 'settings/theme_settings_screen.dart';
import 'settings/about_screen.dart';
import '../services/auth_service.dart';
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
  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Profile Header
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
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF10B981), Color(0xFF14B8A6)],
                    ),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.person,
                    color: Colors.white,
                    size: 40,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Azzahra',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'azzahra@gmail.com',
                  style: TextStyle(
                    fontSize: 13,
                    color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: widget.isDark 
                        ? const Color(0xFF059669).withAlpha((0.2 * 255).round())
                        : const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Bergabung sejak Januari 2025',
                    style: TextStyle(
                      fontSize: 11,
                      color: widget.isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Statistics
          Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  '12',
                  'Surah Dibaca',
                  Icons.menu_book_rounded,
                  widget.isDark ? const Color(0xFF7C3AED) : const Color(0xFFEDE9FE),
                  widget.isDark ? const Color(0xFFE9D5FF) : const Color(0xFF7C3AED),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  '156',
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
                  '8',
                  'Doa Favorit',
                  Icons.bookmark_rounded,
                  widget.isDark ? const Color(0xFF0891B2) : const Color(0xFFCCFBF1),
                  widget.isDark ? const Color(0xFF99F6E4) : const Color(0xFF0891B2),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildStatCard(
                  '24',
                  'Hari Streak',
                  Icons.local_fire_department_rounded,
                  widget.isDark ? const Color(0xFFEA580C) : const Color(0xFFFED7AA),
                  widget.isDark ? const Color(0xFFFED7AA) : const Color(0xFFEA580C),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Menu Items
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
                _buildMenuItem(
                  Icons.language_outlined,
                  'Bahasa',
                  'Indonesia',
                  () {
                    // TODO: Implement language settings
                  },
                ),
                const Divider(height: 1),
                _buildMenuItem(
                  Icons.bookmark_outline,
                  'Bookmark Saya',
                  'Lihat ayat & doa yang disimpan',
                  () {
                    // TODO: Implement bookmarks screen
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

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
                  Icons.share_outlined,
                  'Bagikan Aplikasi',
                  'Ajak teman menggunakan MySoul',
                  () async {
                    // TODO: Implement share functionality
                  },
                ),
                const Divider(height: 1),
                _buildMenuItem(
                  Icons.star_outline,
                  'Beri Rating',
                  'Bantu kami dengan rating 5 bintang',
                  () async {
                    final url = 'https://play.google.com/store/apps/details?id=com.mysoul.app';
                    // Capture messenger before awaiting to avoid using BuildContext across async gaps
                    final messenger = ScaffoldMessenger.of(context);
                    final launched = await launchUrl(Uri.parse(url));
                    if (!launched) {
                      if (!mounted) return;
                      messenger.showSnackBar(
                        const SnackBar(content: Text('Tidak dapat membuka Play Store')),
                      );
                    }
                  },
                ),
                const Divider(height: 1),
                _buildMenuItem(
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
                  Icons.help_outline,
                  'Bantuan & FAQ',
                  'Pusat bantuan pengguna',
                  () {
                    // TODO: Implement help screen
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Logout Button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Keluar'),
                    content: const Text('Apakah Anda yakin ingin keluar?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Batal'),
                      ),
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Keluar'),
                      ),
                    ],
                  ),
                );
              },
              icon: const Icon(Icons.logout),
              label: const Text('Keluar'),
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

          // Footer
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

  Widget _buildStatCard(String value, String label, IconData icon, Color bgColor, Color iconColor) {
    return Container(
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Icon(icon, color: iconColor, size: 24),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 11,
              color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(
    IconData icon,
    String title,
    String subtitle,
    VoidCallback onTap,
  ) {
    return ListTile(
      leading: Icon(
        icon,
        color: widget.isDark ? Colors.white70 : Colors.black87,
      ),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 14,
          color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
        ),
      ),
      subtitle: Text(
        subtitle,
        style: TextStyle(
          fontSize: 12,
          color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
        ),
      ),
      trailing: Icon(
        Icons.arrow_forward_ios,
        size: 16,
        color: widget.isDark ? Colors.grey[600] : Colors.grey[400],
      ),
      onTap: onTap,
    );
  }
}
