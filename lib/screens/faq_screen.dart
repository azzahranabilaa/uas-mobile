import 'package:flutter/material.dart';

class FAQScreen extends StatelessWidget {
  final bool isDark;
  const FAQScreen({super.key, this.isDark = false});

  @override
  Widget build(BuildContext context) {
    final faqs = [
      {
        'question': 'Bagaimana cara menggunakan aplikasi MySoul?',
        'answer': 'MySoul adalah aplikasi spiritual yang menyediakan Al-Qur\'an digital, jadwal sholat, doa harian, dan fitur kiblat. Anda bisa mengakses semua fitur melalui menu navigasi di bagian bawah aplikasi.',
      },
      {
        'question': 'Apakah data saya tersimpan dengan aman?',
        'answer': 'Ya, semua data Anda tersimpan secara lokal di perangkat Anda. Kami tidak menyimpan data pribadi Anda di server.',
      },
      {
        'question': 'Bagaimana cara bookmark ayat Al-Qur\'an?',
        'answer': 'Saat membaca Al-Qur\'an, tekan ikon bookmark di samping ayat yang ingin Anda simpan. Bookmark Anda bisa diakses melalui menu "Bookmark Saya" di halaman Profil.',
      },
      {
        'question': 'Bagaimana cara mengatur pengingat sholat?',
        'answer': 'Buka menu Profil → Pengaturan Notifikasi. Di sana Anda bisa mengatur pengingat untuk waktu sholat dan dzikir harian.',
      },
      {
        'question': 'Apakah aplikasi ini gratis?',
        'answer': 'Ya, MySoul 100% gratis tanpa iklan. Kami berkomitmen menyediakan aplikasi spiritual yang mudah diakses untuk semua orang.',
      },
      {
        'question': 'Bagaimana cara mengubah tema aplikasi?',
        'answer': 'Buka menu Profil → Tema & Tampilan. Anda bisa memilih antara tema terang atau gelap sesuai preferensi Anda.',
      },
      {
        'question': 'Apakah bisa menggunakan aplikasi tanpa internet?',
        'answer': 'Beberapa fitur seperti jadwal sholat dan artikel memerlukan koneksi internet. Namun fitur Al-Qur\'an, doa, dan kiblat bisa digunakan secara offline setelah data diunduh.',
      },
      {
        'question': 'Bagaimana cara menghubungi tim support?',
        'answer': 'Anda bisa menghubungi kami melalui email di support@mysoul.com atau melalui menu "Tentang MySoul" di halaman Profil.',
      },
    ];

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF111827) : const Color(0xFFF0FDF4),
      appBar: AppBar(
        title: const Text('Bantuan & FAQ'),
        backgroundColor: isDark ? const Color(0xFF1F2937) : Colors.white,
        elevation: 0,
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF10B981), Color(0xFF14B8A6)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                Icon(Icons.help_outline, size: 48, color: Colors.white),
                SizedBox(height: 12),
                Text(
                  'Pusat Bantuan',
                  style: TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  'Temukan jawaban untuk pertanyaan Anda',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFFD1FAE5),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // FAQ List
          ...faqs.map((faq) => Container(
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1F2937) : Colors.white,
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    dividerColor: Colors.transparent,
                  ),
                  child: ExpansionTile(
                    tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    leading: Container(
                      width: 40,
                      height: 40,
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF065F46)
                            : const Color(0xFFD1FAE5),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.quiz,
                        color: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
                        size: 20,
                      ),
                    ),
                    title: Text(
                      faq['question']!,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    children: [
                      const Divider(),
                      const SizedBox(height: 8),
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Text(
                          faq['answer']!,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.6,
                            color: isDark ? Colors.grey[400] : Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )),

          const SizedBox(height: 20),

          // Contact Support
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF7C3AED).withOpacity(0.2)
                  : const Color(0xFFEDE9FE),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: const Color(0xFF7C3AED),
                width: 2,
              ),
            ),
            child: Column(
              children: [
                const Icon(
                  Icons.support_agent,
                  size: 48,
                  color: Color(0xFF7C3AED),
                ),
                const SizedBox(height: 12),
                Text(
                  'Masih butuh bantuan?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Tim support kami siap membantu Anda',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: isDark ? Colors.grey[400] : Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () {
                    // TODO: Open email or contact form
                  },
                  icon: const Icon(Icons.email),
                  label: const Text('Hubungi Support'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF7C3AED),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}