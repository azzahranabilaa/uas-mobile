// ============================================
// FILE: lib/screens/doa_screen.dart
// ✅ FIXED: Tracking dzikir setiap kali tap
// ============================================

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../services/doa_api_service.dart';
import '../services/user_stats_manager.dart';
import '../services/bookmark_manager.dart';
import '../models/doa_model.dart';

class DoaScreen extends StatefulWidget {
  final bool isDark;
  const DoaScreen({super.key, this.isDark = false});

  @override
  State<DoaScreen> createState() => _DoaScreenState();
}

class _DoaScreenState extends State<DoaScreen> with SingleTickerProviderStateMixin {
  int _dzikrCount = 0;
  List<DoaModel> _duas = [];
  bool _isLoading = true;
  String? _error;
  String _selectedCategory = 'Semua';
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  
  final List<Map<String, dynamic>> _categories = [
    {'name': 'Semua', 'icon': Icons.grid_view_rounded},
    {'name': 'Harian', 'icon': Icons.wb_sunny_rounded},
    {'name': 'Makanan', 'icon': Icons.restaurant_rounded},
    {'name': 'Tidur', 'icon': Icons.bedtime_rounded},
    {'name': 'Ibadah', 'icon': Icons.mosque_rounded},
    {'name': 'Rumah', 'icon': Icons.home_rounded},
    {'name': 'Perjalanan', 'icon': Icons.directions_car_rounded},
    {'name': 'Lainnya', 'icon': Icons.more_horiz_rounded},
  ];

  @override
  void initState() {
    super.initState();
    _loadDoas();
    
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    
    _pulseAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    super.dispose();
  }

  Future<void> _loadDoas() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final doas = await DoaApiService.getAllDoas();
      if (mounted) {
        setState(() {
          _duas = doas;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal memuat doa';
          _isLoading = false;
        });
      }
    }
  }

  List<DoaModel> get _filteredDuas {
    if (_selectedCategory == 'Semua') {
      return _duas;
    }
    return _duas.where((doa) => doa.category == _selectedCategory).toList();
  }

  // ✅ FIXED: Increment SETIAP KALI tap (bukan per 10x)
  Future<void> _incrementDzikr() async {
    // Trigger pulse animation
    _pulseController.forward().then((_) => _pulseController.reverse());
    
    setState(() => _dzikrCount++);
    
    // ✅ PERBAIKAN: Increment ke database SETIAP KALI tap
    await UserStatsManager.incrementDhikrCount();
    
    // Show celebration for milestones
    if (_dzikrCount % 33 == 0 && mounted) {
      _showMilestoneDialog();
    }
    
    print('✅ Dzikir count: $_dzikrCount - Saved to database');
  }

  void _showMilestoneDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('🎉 Alhamdulillah!'),
        content: Text('Anda telah mencapai $_dzikrCount dzikir!'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Lanjutkan'),
          ),
        ],
      ),
    );
  }

  Future<void> _resetDzikr() async {
    setState(() => _dzikrCount = 0);
    
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('✅ Dzikir telah direset'),
          duration: const Duration(seconds: 2),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  // ✅ TAMBAHAN: Bookmark Doa
  Future<void> _toggleDoaBookmark(DoaModel doa) async {
    final bookmark = BookmarkItem(
      id: doa.id,
      type: 'doa',
      title: doa.title,
      content: doa.arabic,
      translation: doa.translation,
      savedAt: DateTime.now(),
      metadata: {
        'latin': doa.latin,
        'category': doa.category,
      },
    );

    final isBookmarked = await BookmarkManager.isBookmarked(doa.id, 'doa');
    
    if (isBookmarked) {
      await BookmarkManager.removeBookmark(doa.id, 'doa');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('❌ Bookmark dihapus')),
        );
      }
    } else {
      await BookmarkManager.addBookmark(bookmark);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Doa disimpan ke bookmark')),
        );
      }
    }
    
    setState(() {}); // Refresh UI
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();
    final isFromNavigation = ModalRoute.of(context)?.canPop ?? false;

    return Scaffold(
      backgroundColor: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: isFromNavigation ? AppBar(
        backgroundColor: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back_ios_new_rounded,
            color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            size: 20,
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          lang.t('Doa & Dzikir'),
          style: TextStyle(
            color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              Icons.refresh_rounded,
              color: widget.isDark ? Colors.white70 : Colors.grey[700],
            ),
            onPressed: _loadDoas,
          ),
        ],
      ) : null,
      body: RefreshIndicator(
        onRefresh: _loadDoas,
        color: const Color(0xFF10B981),
        child: SafeArea(
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              // Header
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: widget.isDark
                          ? [const Color(0xFF1E3A8A), const Color(0xFF3B82F6)]
                          : [const Color(0xFF3B82F6), const Color(0xFF60A5FA)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF3B82F6).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.favorite_rounded,
                          color: Colors.white,
                          size: 32,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        lang.t('Doa & Dzikir'),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        lang.t('Pengingat Ibadah Harian'),
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Tasbih Digital
              SliverToBoxAdapter(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: widget.isDark
                          ? [const Color(0xFF065F46), const Color(0xFF059669)]
                          : [const Color(0xFF10B981), const Color(0xFF34D399)],
                    ),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF10B981).withOpacity(0.3),
                        blurRadius: 20,
                        offset: const Offset(0, 10),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            '📿 Tasbih Digital',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              'Total: $_dzikrCount',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      
                      // Counter
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 300),
                        transitionBuilder: (child, animation) {
                          return ScaleTransition(scale: animation, child: child);
                        },
                        child: Text(
                          '$_dzikrCount',
                          key: ValueKey<int>(_dzikrCount),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 72,
                            fontWeight: FontWeight.bold,
                            shadows: [
                              Shadow(
                                color: Colors.black26,
                                blurRadius: 10,
                              ),
                            ],
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 24),
                      
                      // Tombol dzikir
                      ScaleTransition(
                        scale: _pulseAnimation,
                        child: InkWell(
                          onTap: _incrementDzikr,
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.1),
                                  blurRadius: 10,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'سُبْحَانَ اللَّهِ',
                                  style: TextStyle(
                                    color: widget.isDark ? const Color(0xFF059669) : const Color(0xFF065F46),
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Tap untuk Berdzikir',
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      
                      const SizedBox(height: 16),
                      
                      // Reset button
                      TextButton.icon(
                        onPressed: _dzikrCount > 0 ? _resetDzikr : null,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(lang.t('Reset Hitungan')),
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.white70,
                          disabledForegroundColor: Colors.white38,
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Category Filter
              SliverToBoxAdapter(
                child: Container(
                  height: 60,
                  margin: const EdgeInsets.symmetric(vertical: 16),
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _categories.length,
                    itemBuilder: (context, index) {
                      final category = _categories[index];
                      final isSelected = category['name'] == _selectedCategory;
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: FilterChip(
                          avatar: Icon(
                            category['icon'] as IconData,
                            size: 18,
                            color: isSelected
                                ? Colors.white
                                : (widget.isDark ? Colors.grey[400] : Colors.grey[600]),
                          ),
                          label: Text(lang.t(category['name'] as String)),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() => _selectedCategory = category['name'] as String);
                          },
                          backgroundColor: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
                          selectedColor: widget.isDark ? const Color(0xFF10B981) : const Color(0xFF34D399),
                          labelStyle: TextStyle(
                            color: isSelected
                                ? Colors.white
                                : (widget.isDark ? Colors.grey[400] : Colors.grey[700]),
                            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                            fontSize: 13,
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                            side: BorderSide(
                              color: isSelected
                                  ? Colors.transparent
                                  : (widget.isDark ? Colors.grey[800]! : Colors.grey[300]!),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),

              // Loading State
              if (_isLoading)
                const SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: Color(0xFF10B981)),
                        SizedBox(height: 16),
                        Text('Memuat doa...', style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
                ),

              // Doa List dengan bookmark button
              if (!_isLoading && _error == null)
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  sliver: SliverList(
                    delegate: SliverChildBuilderDelegate(
                      (context, index) {
                        final doa = _filteredDuas[index];
                        return FutureBuilder<bool>(
                          future: BookmarkManager.isBookmarked(doa.id, 'doa'),
                          builder: (context, snapshot) {
                            final isBookmarked = snapshot.data ?? false;
                            
                            return Container(
                              margin: const EdgeInsets.only(bottom: 12),
                              decoration: BoxDecoration(
                                color: widget.isDark ? const Color(0xFF1E293B) : Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(widget.isDark ? 0.2 : 0.05),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: Theme(
                                data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
                                child: ExpansionTile(
                                  tilePadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                                  childrenPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                                  leading: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFF10B981).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Icon(
                                      _getCategoryIcon(doa.category),
                                      color: const Color(0xFF10B981),
                                      size: 20,
                                    ),
                                  ),
                                  title: Text(
                                    doa.title,
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                                    ),
                                  ),
                                  subtitle: Padding(
                                    padding: const EdgeInsets.only(top: 4),
                                    child: Text(
                                      doa.category,
                                      style: const TextStyle(
                                        fontSize: 12,
                                        color: Color(0xFF10B981),
                                      ),
                                    ),
                                  ),
                                  children: [
                                    const Divider(height: 24),
                                    
                                    // Arabic
                                    Container(
                                      padding: const EdgeInsets.all(16),
                                      decoration: BoxDecoration(
                                        color: widget.isDark 
                                            ? const Color(0xFF065F46).withOpacity(0.2)
                                            : const Color(0xFF10B981).withOpacity(0.05),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Text(
                                        doa.arabic,
                                        textAlign: TextAlign.right,
                                        style: TextStyle(
                                          fontSize: 22,
                                          color: widget.isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
                                          height: 2,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    // Latin
                                    Container(
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: widget.isDark 
                                            ? Colors.white.withOpacity(0.05)
                                            : Colors.grey[50],
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        doa.latin,
                                        style: TextStyle(
                                          fontSize: 14,
                                          fontStyle: FontStyle.italic,
                                          color: widget.isDark ? Colors.grey[400] : Colors.grey[700],
                                          height: 1.5,
                                        ),
                                      ),
                                    ),
                                    
                                    const SizedBox(height: 12),
                                    
                                    // Translation
                                    Row(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Container(
                                          margin: const EdgeInsets.only(top: 2),
                                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF3B82F6).withOpacity(0.1),
                                            borderRadius: BorderRadius.circular(6),
                                          ),
                                          child: const Text(
                                            'Artinya',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Color(0xFF3B82F6),
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            doa.translation,
                                            style: TextStyle(
                                              fontSize: 13,
                                              color: widget.isDark ? Colors.grey[300] : Colors.grey[800],
                                              height: 1.5,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    // ✅ Bookmark Button
                                    SizedBox(
                                      width: double.infinity,
                                      child: OutlinedButton.icon(
                                        onPressed: () => _toggleDoaBookmark(doa),
                                        icon: Icon(
                                          isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
                                          size: 18,
                                        ),
                                        label: Text(
                                          isBookmarked ? 'Hapus dari Bookmark' : 'Simpan ke Bookmark',
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                        style: OutlinedButton.styleFrom(
                                          foregroundColor: isBookmarked 
                                              ? Colors.red 
                                              : const Color(0xFF10B981),
                                          side: BorderSide(
                                            color: isBookmarked 
                                                ? Colors.red 
                                                : const Color(0xFF10B981),
                                          ),
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(8),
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
                      childCount: _filteredDuas.length,
                    ),
                  ),
                ),

              const SliverToBoxAdapter(child: SizedBox(height: 24)),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category) {
      case 'Harian': return Icons.wb_sunny_rounded;
      case 'Makanan': return Icons.restaurant_rounded;
      case 'Tidur': return Icons.bedtime_rounded;
      case 'Ibadah':
      case 'Masjid': return Icons.mosque_rounded;
      case 'Rumah': return Icons.home_rounded;
      case 'Perjalanan': return Icons.directions_car_rounded;
      default: return Icons.auto_awesome_rounded;
    }
  }
}