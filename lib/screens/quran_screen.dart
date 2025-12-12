// lib/screens/quran_screen.dart
// ✅ ENHANCED VERSION - Modern UI Design + Search Error Handling

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/quran_api_service.dart';
import '../services/user_stats_manager.dart';
import '../services/bookmark_manager.dart';
import '../widgets/translated_text.dart';
import '../providers/language_provider.dart';

class QuranScreen extends StatefulWidget {
  final bool isDark;
  const QuranScreen({super.key, this.isDark = false});

  @override
  State<QuranScreen> createState() => _QuranScreenState();
}

class _QuranScreenState extends State<QuranScreen> with SingleTickerProviderStateMixin {
  List<dynamic> _surahs = [];
  String _searchQuery = '';
  bool _isLoading = true;
  String? _error;
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  final ScrollController _scrollController = ScrollController();
  bool _showScrollToTop = false;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _loadSurahList();
    _scrollController.addListener(_scrollListener);
  }

  void _scrollListener() {
    if (_scrollController.offset > 200 && !_showScrollToTop) {
      setState(() => _showScrollToTop = true);
    } else if (_scrollController.offset <= 200 && _showScrollToTop) {
      setState(() => _showScrollToTop = false);
    }
  }

  @override
  void dispose() {
    _animationController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSurahList() async {
    if (!mounted) return;
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final surahs = await QuranApiService.getSurahList();
      if (mounted) {
        setState(() {
          _surahs = surahs ?? [];
          _isLoading = false;
        });
        _animationController.forward();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Error: $e';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _toggleAyatBookmark({
    required String surahName,
    required int surahNumber,
    required int ayahNumber,
    required String arabicText,
    required String translation,
  }) async {
    final bookmarkId = '$surahNumber:$ayahNumber';
    
    final bookmark = BookmarkItem(
      id: bookmarkId,
      type: 'ayat',
      title: '$surahName - Ayat $ayahNumber',
      content: arabicText,
      translation: translation,
      savedAt: DateTime.now(),
      metadata: {
        'surah_number': surahNumber,
        'ayah_number': ayahNumber,
        'surah_name': surahName,
      },
    );

    final isBookmarked = await BookmarkManager.isBookmarked(bookmarkId, 'ayat');
    
    if (isBookmarked) {
      await BookmarkManager.removeBookmark(bookmarkId, 'ayat');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.bookmark_remove, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Bookmark dihapus'),
              ],
            ),
            backgroundColor: Colors.red.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    } else {
      await BookmarkManager.addBookmark(bookmark);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Row(
              children: [
                Icon(Icons.bookmark_added, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text('Ayat disimpan ke bookmark'),
              ],
            ),
            backgroundColor: Colors.green.shade400,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            duration: const Duration(seconds: 2),
          ),
        );
      }
    }
    
    setState(() {});
  }

  Future<void> _openSurah(Map<String, dynamic> surah) async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
            borderRadius: BorderRadius.circular(16),
          ),
          child: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(color: Color(0xFF7C3AED)),
              SizedBox(height: 16),
              Text('Memuat ayat...', style: TextStyle(fontSize: 14)),
            ],
          ),
        ),
      ),
    );

    try {
      final nomor = surah['nomor'] as int;
      final surahDetail = await QuranApiService.getSurahDetail(nomor);

      if (!mounted) return;
      Navigator.pop(context);

      if (surahDetail == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              Provider.of<LanguageProvider>(context, listen: false)
                  .t('Gagal memuat detail surah'),
            ),
          ),
        );
        return;
      }

      await UserStatsManager.incrementPrayerCount();

      final ayatList = surahDetail['ayat'] as List<dynamic>? ?? [];

      await showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (ctx) {
          return StatefulBuilder(
            builder: (context, setModalState) {
              return Container(
                height: MediaQuery.of(ctx).size.height * 0.9,
                decoration: BoxDecoration(
                  color: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
                child: Column(
                  children: [
                    // ✨ HEADER SURAH DENGAN GRADIENT
                    Container(
                      padding: const EdgeInsets.fromLTRB(20, 16, 20, 20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          colors: widget.isDark
                              ? [const Color(0xFF581C87), const Color(0xFF7C3AED)]
                              : [const Color(0xFF7C3AED), const Color(0xFF9333EA)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(28),
                        ),
                      ),
                      child: Column(
                        children: [
                          // Drag indicator
                          Container(
                            width: 40,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.white38,
                              borderRadius: BorderRadius.circular(2),
                            ),
                          ),
                          const SizedBox(height: 20),
                          
                          // Icon & Nama Surah
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.15),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.menu_book_rounded,
                              color: Colors.white,
                              size: 32,
                            ),
                          ),
                          const SizedBox(height: 12),
                          
                          Text(
                            surah['namaLatin'] ?? surah['nama_latin'] ?? '',
                            style: const TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 6),
                          
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${surah['arti'] ?? ''} • ${surah['jumlahAyat'] ?? surah['jumlah_ayat'] ?? 0} Ayat',
                              style: const TextStyle(
                                fontSize: 13,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // ✨ LIST AYAT DENGAN DESIGN MODERN
                    Expanded(
                      child: ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: ayatList.length,
                        itemBuilder: (context, i) {
                          final ayat = ayatList[i] as Map<String, dynamic>;
                          final nomorAyat = ayat['nomorAyat'] ?? i + 1;
                          final teksArab = ayat['teksArab'] ?? ayat['ar'] ?? '';
                          final terjemahan =
                              ayat['teksIndonesia'] ?? ayat['id'] ?? '';

                          final bookmarkId = '$nomor:$nomorAyat';

                          return FutureBuilder<bool>(
                            future: BookmarkManager.isBookmarked(
                              bookmarkId,
                              'ayat',
                            ),
                            builder: (context, snapshot) {
                              final isBookmarked = snapshot.data ?? false;

                              return Container(
                                margin: const EdgeInsets.only(bottom: 16),
                                decoration: BoxDecoration(
                                  color: widget.isDark
                                      ? const Color(0xFF374151)
                                      : const Color(0xFFF9FAFB),
                                  borderRadius: BorderRadius.circular(16),
                                  border: Border.all(
                                    color: widget.isDark
                                        ? const Color(0xFF4B5563)
                                        : const Color(0xFFE5E7EB),
                                    width: 1,
                                  ),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withOpacity(0.03),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Header Ayat
                                    Container(
                                      padding: const EdgeInsets.all(14),
                                      decoration: BoxDecoration(
                                        color: widget.isDark
                                            ? const Color(0xFF581C87).withOpacity(0.3)
                                            : const Color(0xFFF3E8FF),
                                        borderRadius: const BorderRadius.only(
                                          topLeft: Radius.circular(16),
                                          topRight: Radius.circular(16),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Container(
                                            width: 36,
                                            height: 36,
                                            decoration: BoxDecoration(
                                              gradient: LinearGradient(
                                                colors: widget.isDark
                                                    ? [
                                                        const Color(0xFF581C87),
                                                        const Color(0xFF7C3AED)
                                                      ]
                                                    : [
                                                        const Color(0xFF7C3AED),
                                                        const Color(0xFF9333EA)
                                                      ],
                                              ),
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: Text(
                                                '$nomorAyat',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontWeight: FontWeight.bold,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ),
                                          ),
                                          
                                          // Bookmark Button
                                          Container(
                                            decoration: BoxDecoration(
                                              color: isBookmarked
                                                  ? const Color(0xFF10B981)
                                                      .withOpacity(0.15)
                                                  : Colors.transparent,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: IconButton(
                                              onPressed: () async {
                                                await _toggleAyatBookmark(
                                                  surahName:
                                                      surah['namaLatin'] ??
                                                          surah['nama_latin'] ??
                                                          'Surah',
                                                  surahNumber: nomor,
                                                  ayahNumber: nomorAyat as int,
                                                  arabicText: teksArab,
                                                  translation: terjemahan,
                                                );
                                                setModalState(() {});
                                              },
                                              icon: Icon(
                                                isBookmarked
                                                    ? Icons.bookmark
                                                    : Icons.bookmark_outline,
                                                color: isBookmarked
                                                    ? const Color(0xFF10B981)
                                                    : (widget.isDark
                                                        ? Colors.grey[500]
                                                        : Colors.grey[600]),
                                                size: 22,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),

                                    // Teks Arab
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          20, 20, 20, 12),
                                      child: Text(
                                        teksArab,
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          fontSize: 28,
                                          height: 2.2,
                                          fontWeight: FontWeight.w600,
                                          color: widget.isDark
                                              ? Colors.white
                                              : const Color(0xFF1F2937),
                                        ),
                                      ),
                                    ),

                                    // Divider
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 20),
                                      child: Divider(
                                        color: widget.isDark
                                            ? Colors.white12
                                            : Colors.black12,
                                        thickness: 1,
                                      ),
                                    ),

                                    // Terjemahan
                                    Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                          20, 12, 20, 20),
                                      child: Text(
                                        terjemahan,
                                        style: TextStyle(
                                          fontSize: 15,
                                          height: 1.8,
                                          color: widget.isDark
                                              ? Colors.grey[300]
                                              : const Color(0xFF374151),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      );
    } catch (e) {
      if (mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              '${Provider.of<LanguageProvider>(context, listen: false).t('Terjadi kesalahan:')} $e',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final filteredSurahs = _surahs.where((surah) {
      final name = (surah['namaLatin'] ?? surah['nama_latin'] ?? '').toString();
      final meaning = (surah['arti'] ?? '').toString();
      return name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          meaning.toLowerCase().contains(_searchQuery.toLowerCase());
    }).toList();

    final isFromNavigation = ModalRoute.of(context)?.canPop ?? false;

    return Scaffold(
      backgroundColor: widget.isDark
          ? const Color(0xFF111827)
          : const Color(0xFFF9FAFB),
      appBar: isFromNavigation
          ? AppBar(
              backgroundColor: widget.isDark
                  ? const Color(0xFF111827)
                  : Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: widget.isDark
                      ? Colors.white
                      : const Color(0xFF1F2937),
                ),
                onPressed: () => Navigator.pop(context),
              ),
              title: const TranslatedText(
                'Al-Qur\'an Digital',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            )
          : null,
      body: Column(
        children: [
          // ✨ HEADER COMPACT
          if (!isFromNavigation)
            Container(
              margin: const EdgeInsets.all(20),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: widget.isDark
                      ? [const Color(0xFF581C87), const Color(0xFF7C3AED)]
                      : [const Color(0xFF7C3AED), const Color(0xFF9333EA)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF7C3AED).withOpacity(0.3),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'القرآن الكريم',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        SizedBox(height: 4),
                        TranslatedText(
                          'Al-Qur\'an Digital',
                          style: TextStyle(
                            fontSize: 13,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // ✨ SEARCH BAR
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            margin: const EdgeInsets.only(bottom: 16),
            child: GestureDetector(
              onTap: () {
                showModalBottomSheet(
                  context: context,
                  isScrollControlled: true,
                  backgroundColor: Colors.transparent,
                  builder: (ctx) {
                    return Container(
                      padding: EdgeInsets.only(
                        bottom: MediaQuery.of(ctx).viewInsets.bottom,
                      ),
                      decoration: BoxDecoration(
                        color: widget.isDark
                            ? const Color(0xFF1F2937)
                            : Colors.white,
                        borderRadius: const BorderRadius.vertical(
                          top: Radius.circular(20),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 40,
                              height: 4,
                              decoration: BoxDecoration(
                                color: Colors.grey[300],
                                borderRadius: BorderRadius.circular(2),
                              ),
                            ),
                            const SizedBox(height: 20),
                            const TranslatedText(
                              'Cari Surah',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextField(
                              autofocus: true,
                              decoration: InputDecoration(
                                hintText: lang.t('Ketik nama surah...'),
                                prefixIcon: const Icon(Icons.search),
                                filled: true,
                                fillColor: widget.isDark
                                    ? const Color(0xFF374151)
                                    : const Color(0xFFF3F4F6),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(12),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() => _searchQuery = value);
                              },
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () => Navigator.pop(ctx),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF7C3AED),
                                  padding:
                                      const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: Text(
                                  lang.t('Tutup'),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                );
              },
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? const Color(0xFF1F2937)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: widget.isDark
                        ? const Color(0xFF374151)
                        : const Color(0xFFE5E7EB),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.search,
                      color: widget.isDark
                          ? Colors.grey[500]
                          : Colors.grey[600],
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _searchQuery.isEmpty
                            ? lang.t('Cari surah...')
                            : _searchQuery,
                        style: TextStyle(
                          color: _searchQuery.isEmpty
                              ? (widget.isDark
                                  ? Colors.grey[500]
                                  : Colors.grey[400])
                              : (widget.isDark
                                  ? Colors.white
                                  : const Color(0xFF1F2937)),
                        ),
                      ),
                    ),
                    if (_searchQuery.isNotEmpty)
                      GestureDetector(
                        onTap: () => setState(() => _searchQuery = ''),
                        child: Icon(
                          Icons.close,
                          size: 20,
                          color: widget.isDark
                              ? Colors.grey[500]
                              : Colors.grey[600],
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),

          // ✨ LIST SURAH
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(
                      color: Color(0xFF7C3AED),
                    ),
                  )
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.error_outline,
                                size: 64, color: Colors.red),
                            const SizedBox(height: 16),
                            Text(_error!),
                            const SizedBox(height: 16),
                            ElevatedButton(
                              onPressed: _loadSurahList,
                              child: const TranslatedText('Coba Lagi'),
                            ),
                          ],
                        ),
                      )
                    // ✅ ERROR HANDLING: SURAH TIDAK DITEMUKAN
                    : filteredSurahs.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(24),
                                  decoration: BoxDecoration(
                                    color: widget.isDark
                                        ? const Color(0xFF7C3AED).withOpacity(0.1)
                                        : const Color(0xFFF3E8FF),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.search_off,
                                    size: 64,
                                    color: widget.isDark
                                        ? const Color(0xFF7C3AED)
                                        : const Color(0xFF9333EA),
                                  ),
                                ),
                                const SizedBox(height: 24),
                                Text(
                                  lang.t('Surah tidak ditemukan'),
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: widget.isDark
                                        ? Colors.white
                                        : const Color(0xFF1F2937),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  lang.t('Coba kata kunci lain'),
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: widget.isDark
                                        ? Colors.grey[400]
                                        : Colors.grey[600],
                                  ),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    setState(() => _searchQuery = '');
                                  },
                                  icon: const Icon(Icons.refresh),
                                  label: Text(lang.t('Reset Pencarian')),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFF7C3AED),
                                    foregroundColor: Colors.white,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 24,
                                      vertical: 12,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          )
                        : FadeTransition(
                            opacity: _fadeAnimation,
                            child: ListView.builder(
                              controller: _scrollController,
                              padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                              itemCount: filteredSurahs.length,
                              itemBuilder: (context, index) {
                                final surah =
                                    filteredSurahs[index] as Map<String, dynamic>;
                                final nomor = surah['nomor'] ?? index + 1;
                                final namaLatin =
                                    surah['namaLatin'] ?? surah['nama_latin'] ?? '';
                                final arti = surah['arti'] ?? '';
                                final jumlahAyat =
                                    surah['jumlahAyat'] ?? surah['jumlah_ayat'] ?? 0;
                                final tempatTurun = surah['tempatTurun'] ??
                                    surah['tempat_turun'] ??
                                    '';

                                return Container(
                                  margin: const EdgeInsets.only(bottom: 12),
                                  decoration: BoxDecoration(
                                    color: widget.isDark
                                        ? const Color(0xFF1F2937)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: widget.isDark
                                          ? const Color(0xFF374151)
                                          : const Color(0xFFE5E7EB),
                                      width: 1,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.04),
                                        blurRadius: 8,
                                        offset: const Offset(0, 2),
                                      ),
                                    ],
                                  ),
                                  child: Material(
                                    color: Colors.transparent,
                                    child: InkWell(
                                      borderRadius: BorderRadius.circular(16),
                                      onTap: () => _openSurah(surah),
                                      child: Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: Row(
                                          children: [
                                            // Nomor Surah dengan Gradient
                                            Container(
                                              width: 48,
                                              height: 48,
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: widget.isDark
                                                      ? [
                                                          const Color(0xFF581C87),
                                                          const Color(0xFF7C3AED)
                                                        ]
                                                      : [
                                                          const Color(0xFF7C3AED),
                                                          const Color(0xFF9333EA)
                                                        ],
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(12),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  '$nomor',
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 16,
                                                  ),
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 16),
                                            
                                            // Info Surah
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    namaLatin,
                                                    style: TextStyle(
                                                      fontWeight: FontWeight.bold,
                                                      fontSize: 16,
                                                      color: widget.isDark
                                                          ? Colors.white
                                                          : const Color(0xFF1F2937),
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '$arti • $jumlahAyat ${lang.t('Ayat')}',
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color: widget.isDark
                                                          ? Colors.grey[400]
                                                          : Colors.grey[600],
                                                    ),
                                                  ),
                                                  const SizedBox(height: 6),
                                                  Container(
                                                    padding:
                                                        const EdgeInsets.symmetric(
                                                      horizontal: 8,
                                                      vertical: 4,
                                                    ),
                                                    decoration: BoxDecoration(
                                                      color: widget.isDark
                                                          ? const Color(0xFF7C3AED)
                                                              .withOpacity(0.2)
                                                          : const Color(0xFFF3E8FF),
                                                      borderRadius:
                                                          BorderRadius.circular(6),
                                                    ),
                                                    child: Text(
                                                      tempatTurun,
                                                      style: TextStyle(
                                                        fontSize: 11,
                                                        color: widget.isDark
                                                            ? const Color(0xFFE9D5FF)
                                                            : const Color(0xFF7C3AED),
                                                        fontWeight: FontWeight.w600,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ),
                                            
                                            Icon(
                                              Icons.arrow_forward_ios,
                                              size: 16,
                                              color: widget.isDark
                                                  ? Colors.grey[600]
                                                  : Colors.grey[400],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
      
      // ✨ FLOATING SCROLL TO TOP
      floatingActionButton: _showScrollToTop
          ? FloatingActionButton(
              mini: true,
              backgroundColor: const Color(0xFF7C3AED),
              onPressed: () {
                _scrollController.animateTo(
                  0,
                  duration: const Duration(milliseconds: 500),
                  curve: Curves.easeInOut,
                );
              },
              child: const Icon(Icons.arrow_upward, color: Colors.white),
            )
          : null,
    );
  }
}