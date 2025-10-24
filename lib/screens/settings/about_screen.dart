import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class AboutScreen extends StatelessWidget {
  final bool isDark;
  
  const AboutScreen({super.key, this.isDark = false});

  Future<void> _launchURL(String url) async {
    if (!await launchUrl(Uri.parse(url))) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tentang MySoul'),
        backgroundColor: isDark ? const Color(0xFF1F2937) : Colors.white,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          Container(
            alignment: Alignment.center,
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Image.asset(
                  'assets/icon/icon.png',
                  width: 100,
                  height: 100,
                ),
                const SizedBox(height: 16),
                const Text(
                  'MySoul',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Versi 1.0.0',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Tentang Aplikasi'),
            subtitle: const Text(
              'MySoul adalah aplikasi yang dirancang untuk membantu Anda dalam perjalanan spiritual. '
              'Dilengkapi dengan fitur Al-Quran, jadwal sholat, kiblat, doa harian, dan artikel islami.',
            ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.email_outlined),
            title: const Text('Kontak'),
            subtitle: const Text('Hubungi kami untuk saran dan masukan'),
            onTap: () => _launchURL('mailto:support@mysoul.com'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.star_outline),
            title: const Text('Beri Rating'),
            subtitle: const Text('Beri rating di Play Store'),
            onTap: () => _launchURL('https://play.google.com/store/apps/details?id=com.mysoul.app'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.share_outlined),
            title: const Text('Bagikan Aplikasi'),
            subtitle: const Text('Bagikan aplikasi ke teman dan keluarga'),
            onTap: () {
              // TODO: Implement share functionality
            },
          ),
          const Divider(),
          const ListTile(
            leading: Icon(Icons.code),
            title: Text('Versi'),
            subtitle: Text('1.0.0 (Build 1)'),
          ),
        ],
      ),
    );
  }
}