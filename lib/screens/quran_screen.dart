import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle, Clipboard, ClipboardData;
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

class QuranScreen extends StatefulWidget {
  final bool isDark;
  const QuranScreen({super.key, this.isDark = false});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> {
  final List<Map<String, dynamic>> _surahs = [
    {'no': 1, 'name': 'Al-Fatihah', 'meaning': 'Pembukaan', 'ayat': 7, 'type': 'Makkiyah'},
    {'no': 2, 'name': 'Al-Baqarah', 'meaning': 'Sapi Betina', 'ayat': 286, 'type': 'Madaniyah'},
    {'no': 3, 'name': 'Ali \'Imran', 'meaning': 'Keluarga Imran', 'ayat': 200, 'type': 'Madaniyah'},
    {'no': 18, 'name': 'Al-Kahf', 'meaning': 'Gua', 'ayat': 110, 'type': 'Makkiyah'},
    {'no': 36, 'name': 'Yasin', 'meaning': 'Yasin', 'ayat': 83, 'type': 'Makkiyah'},
    {'no': 55, 'name': 'Ar-Rahman', 'meaning': 'Yang Maha Pengasih', 'ayat': 78, 'type': 'Madaniyah'},
    {'no': 56, 'name': 'Al-Waqi\'ah', 'meaning': 'Hari Kiamat', 'ayat': 96, 'type': 'Makkiyah'},
    {'no': 67, 'name': 'Al-Mulk', 'meaning': 'Kerajaan', 'ayat': 30, 'type': 'Makkiyah'},
    {'no': 78, 'name': 'An-Naba', 'meaning': 'Berita Besar', 'ayat': 40, 'type': 'Makkiyah'},
  ];

  String _searchQuery = '';
  Map<String, List<String>> _verses = {};
  Set<String> _ayatBookmarks = {}; // format: 'SurahName:ayatNumber'

  @override
  void initState() {
    super.initState();
    _loadVersesAsset();
    _loadAyatBookmarks();
  }

  Future<void> _loadVersesAsset() async {
    try {
      final jsonStr = await rootBundle.loadString('assets/quran_verses.json');
      final Map<String, dynamic> data = json.decode(jsonStr);
      setState(() {
        _verses = data.map((k, v) => MapEntry(k, List<String>.from(v)));
      });
    } catch (e) {
      // Log error to help debugging; keep _verses empty on failure
      debugPrint('Failed to load quran verses asset: $e');
    }
  }

  Future<void> _loadAyatBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('ayat_bookmarks') ?? [];
      setState(() => _ayatBookmarks = list.toSet());
    } catch (e) {
      debugPrint('Failed to load ayat bookmarks: $e');
    }
  }

  Future<void> _toggleAyatBookmark(String surahName, int ayat) async {
    final key = '$surahName:$ayat';
    final prefs = await SharedPreferences.getInstance();
    if (_ayatBookmarks.contains(key)) {
      _ayatBookmarks.remove(key);
    } else {
      _ayatBookmarks.add(key);
    }
    await prefs.setStringList('ayat_bookmarks', _ayatBookmarks.toList());
    setState(() {});
  }

  Future<void> _openSurah(Map<String, dynamic> surah) async {
    final int ayatCount = surah['ayat'] as int;
    // show modal bottom sheet with list of ayat
    await showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        String query = '';
        final versesForSurah = _verses[surah['name']] ?? [];
        return SafeArea(
          child: SizedBox(
            height: MediaQuery.of(ctx).size.height * 0.75,
            child: StatefulBuilder(
              builder: (bCtx, setSheetState) {
                final scrollController = ScrollController();
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text('${surah['name']} — $ayatCount Ayat', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          ),
                          const SizedBox(width: 12),
                          SizedBox(
                            width: 120,
                            child: Row(
                              children: [
                                Expanded(
                                  child: TextField(
                                    keyboardType: TextInputType.number,
                                    decoration: const InputDecoration(hintText: 'Ke ayat'),
                                    onSubmitted: (v) {
                                      final n = int.tryParse(v);
                                      if (n != null && n > 0 && n <= ayatCount) {
                                        final offset = (n - 1) * 72.0; // approx item height
                                        scrollController.animateTo(offset, duration: const Duration(milliseconds: 300), curve: Curves.easeInOut);
                                      }
                                    },
                                  ),
                                ),
                                IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.of(ctx).pop()),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      child: TextField(
                        decoration: const InputDecoration(hintText: 'Cari ayat...'),
                        onChanged: (v) {
                          query = v.toLowerCase();
                          setSheetState(() {});
                        },
                      ),
                    ),
                    Expanded(
                      child: ListView.builder(
                        controller: scrollController,
                        itemCount: ayatCount,
                        itemBuilder: (c, i) {
                          final ayatNumber = i + 1;
                          final verseText = (versesForSurah.length >= ayatNumber) ? versesForSurah[ayatNumber - 1] : null;
                          if (query.isNotEmpty && verseText != null && !verseText.toLowerCase().contains(query)) {
                            // hide this item
                            return const SizedBox.shrink();
                          }
                          final bookmarkKey = '${surah['name']}:$ayatNumber';
                          final isBookmarked = _ayatBookmarks.contains(bookmarkKey);
                          return ListTile(
                            title: Text('Ayat $ayatNumber'),
                            subtitle: Text(verseText ?? 'Teks ayat belum tersedia'),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: Icon(isBookmarked ? Icons.bookmark : Icons.bookmark_outline),
                                  onPressed: () => _toggleAyatBookmark(surah['name'], ayatNumber),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.copy),
                                  onPressed: () {
                                    final text = verseText ?? '${surah['name']} — Ayat $ayatNumber';
                                    Clipboard.setData(ClipboardData(text: text));
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Teks ayat disalin')));
                                  },
                                ),
                                IconButton(
                                  icon: const Icon(Icons.share),
                                  onPressed: () {
                                    final text = verseText ?? '${surah['name']} — Ayat $ayatNumber';
                                    // Use SharePlus instance API (newer API expects ShareParams)
                                    SharePlus.instance.share(ShareParams(text: text));
                                  },
                                ),
                              ],
                            ),
                            onTap: () {
                              // Show the verse text (from asset or placeholder) using bottom-sheet context
                              showDialog(
                                context: ctx,
                                builder: (dctx) => AlertDialog(
                                  title: Text('${surah['name']} — Ayat $ayatNumber'),
                                  content: SingleChildScrollView(
                                    child: Text(verseText ?? 'Teks ayat belum tersedia. Replace with real data if available.'),
                                  ),
                                  actions: [
                                    TextButton(onPressed: () => Navigator.of(dctx).pop(), child: const Text('Tutup')),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                );
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredSurahs = _surahs.where((surah) {
      return surah['name'].toString().toLowerCase().contains(_searchQuery.toLowerCase()) ||
             surah['meaning'].toString().toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Al-Qur\'an'),
        backgroundColor: widget.isDark ? const Color(0xFF581C87) : const Color(0xFF7C3AED),
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              color: widget.isDark ? const Color(0xFF111827) : const Color(0xFFF0FDF4),
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
              child: Column(
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: widget.isDark ? const Color(0xFF581C87) : const Color(0xFFEDE9FE),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        Icon(
                          Icons.menu_book_rounded,
                          color: widget.isDark ? const Color(0xFFE9D5FF) : const Color(0xFF7C3AED),
                          size: 32,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'القرآن الكريم',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Al-Qur\'an Digital',
                          style: TextStyle(
                            fontSize: 13,
                            color: widget.isDark ? const Color(0xFFE9D5FF) : const Color(0xFF7C3AED),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    onChanged: (value) => setState(() => _searchQuery = value),
                    decoration: InputDecoration(
                      hintText: 'Cari surah...',
                      prefixIcon: const Icon(Icons.search),
                      filled: true,
                      fillColor: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            
            // Surah List
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(20),
                itemCount: filteredSurahs.length,
                itemBuilder: (context, index) {
                  final surah = filteredSurahs[index];
                  return Container(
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
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                      leading: Container(
                        width: 45,
                        height: 45,
                        decoration: BoxDecoration(
                          color: widget.isDark ? const Color(0xFF581C87) : const Color(0xFFEDE9FE),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Center(
                          child: Text(
                            '${surah['no']}',
                            style: TextStyle(
                              color: widget.isDark ? const Color(0xFFE9D5FF) : const Color(0xFF7C3AED),
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),
                      ),
                      title: Text(
                        surah['name'],
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(
                            '${surah['meaning']} • ${surah['ayat']} Ayat',
                            style: TextStyle(
                              fontSize: 12,
                              color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: widget.isDark
                                  ? const Color(0xFF7C3AED).withAlpha((0.2 * 255).round())
                                  : const Color(0xFFFAF5FF),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              surah['type'],
                              style: TextStyle(
                                fontSize: 10,
                                color: widget.isDark ? const Color(0xFFE9D5FF) : const Color(0xFF7C3AED),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      trailing: Icon(
                        Icons.arrow_forward_ios,
                        size: 16,
                        color: widget.isDark ? Colors.grey[600] : Colors.grey[400],
                      ),
                      onTap: () => _openSurah(surah),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}