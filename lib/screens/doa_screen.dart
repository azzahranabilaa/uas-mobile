import 'package:flutter/material.dart';

class DoaScreen extends StatefulWidget {
  final bool isDark;
  const DoaScreen({super.key, this.isDark = false});

  @override
  State<DoaScreen> createState() => _DoaScreenState();
}

class _DoaScreenState extends State<DoaScreen> {
  int _dzikrCount = 0;

  final List<Map<String, String>> _duas = [
    {
      'title': 'Doa Pagi',
      'arabic': 'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ',
      'latin': 'Ashbahna wa ashbahal mulku lillah',
      'meaning': 'Kami telah memasuki waktu pagi dan kerajaan hanya milik Allah'
    },
    {
      'title': 'Doa Sebelum Makan',
      'arabic': 'بِسْمِ اللَّهِ وَعَلَى بَرَكَةِ اللَّهِ',
      'latin': 'Bismillahi wa \'ala barakatillah',
      'meaning': 'Dengan menyebut nama Allah dan atas berkah Allah'
    },
    {
      'title': 'Doa Keluar Rumah',
      'arabic': 'بِسْمِ اللَّهِ تَوَكَّلْتُ عَلَى اللَّهِ',
      'latin': 'Bismillahi tawakkaltu \'alallah',
      'meaning': 'Dengan nama Allah, aku bertawakal kepada Allah'
    },
    {
      'title': 'Doa Petang',
      'arabic': 'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ',
      'latin': 'Amsaina wa amsal mulku lillah',
      'meaning': 'Kami telah memasuki waktu petang dan kerajaan hanya milik Allah'
    },
    {
      'title': 'Doa Sebelum Tidur',
      'arabic': 'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      'latin': 'Bismika Allahumma amutu wa ahya',
      'meaning': 'Dengan nama-Mu ya Allah aku mati dan aku hidup'
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Doa & Dzikir'),
        backgroundColor: widget.isDark ? const Color(0xFF881337) : const Color(0xFFE11D48),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            children: [
              // Header card
              Container(
                decoration: BoxDecoration(
                  color: widget.isDark ? const Color(0xFF881337) : const Color(0xFFFFE4E6),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.favorite_rounded,
                      color: widget.isDark ? const Color(0xFFFCE7F3) : const Color(0xFFE11D48),
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Doa & Dzikir',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Pengingat Ibadah Harian',
                      style: TextStyle(
                        fontSize: 13,
                        color: widget.isDark ? const Color(0xFFFCE7F3) : const Color(0xFFE11D48),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Tasbih Digital
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.isDark
                        ? [const Color(0xFF065F46), const Color(0xFF0F766E)]
                        : [const Color(0xFF059669), const Color(0xFF14B8A6)],
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF059669).withAlpha((0.3 * 255).round()),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    const Text(
                      'Tasbih Digital',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '$_dzikrCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 56,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    InkWell(
                      onTap: () => setState(() => _dzikrCount++),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha((0.2 * 255).round()),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Center(
                          child: Text(
                            'سُبْحَانَ اللَّهِ',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () => setState(() => _dzikrCount = 0),
                      child: const Text(
                        'Reset',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

      // Doa List
      ..._duas.map((doa) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    decoration: BoxDecoration(
                      color: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withAlpha((0.05 * 255).round()),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: ExpansionTile(
                      tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      title: Text(
                        doa['title']!,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                        ),
                      ),
                      trailing: Icon(
                        Icons.keyboard_arrow_down,
                        color: widget.isDark ? Colors.grey[600] : Colors.grey[400],
                      ),
                      children: [
                        const Divider(),
                        const SizedBox(height: 12),
                        Text(
                          doa['arabic']!,
                          textAlign: TextAlign.right,
                          style: TextStyle(
                            fontSize: 20,
                            color: widget.isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
                            height: 2,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          doa['latin']!,
                          style: TextStyle(
                            fontSize: 13,
                            fontStyle: FontStyle.italic,
                            color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Artinya: ${doa['meaning']}',
                          style: TextStyle(
                            fontSize: 12,
                            color: widget.isDark ? Colors.grey[500] : Colors.grey[700],
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}