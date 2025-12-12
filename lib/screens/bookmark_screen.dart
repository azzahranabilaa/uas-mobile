// lib/screens/bookmark_screen.dart
import 'package:flutter/material.dart';
import '../services/bookmark_manager.dart';

class BookmarkScreen extends StatefulWidget {
  final bool isDark;
  const BookmarkScreen({super.key, this.isDark = false});

  @override
  State<BookmarkScreen> createState() => _BookmarkScreenState();
}

class _BookmarkScreenState extends State<BookmarkScreen> {
  List<BookmarkItem> _bookmarks = [];
  String _selectedFilter = 'Semua';
  bool _isLoading = true;

  final List<Map<String, dynamic>> _filters = [
    {'name': 'Semua', 'icon': Icons.grid_view_rounded, 'type': 'all'},
    {'name': 'Ayat', 'icon': Icons.menu_book_rounded, 'type': 'ayat'},
    {'name': 'Doa', 'icon': Icons.auto_awesome_rounded, 'type': 'doa'},
    {'name': 'Artikel', 'icon': Icons.article_rounded, 'type': 'article'},
  ];

  @override
  void initState() {
    super.initState();
    _loadBookmarks();
  }

  Future<void> _loadBookmarks() async {
    setState(() => _isLoading = true);
    
    try {
      final bookmarks = await BookmarkManager.getAllBookmarks();
      if (mounted) {
        setState(() {
          _bookmarks = bookmarks;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  List<BookmarkItem> get _filteredBookmarks {
    if (_selectedFilter == 'Semua') {
      return _bookmarks;
    }
    
    final filterType = _filters.firstWhere(
      (f) => f['name'] == _selectedFilter,
      orElse: () => {'type': 'all'},
    )['type'];
    
    return _bookmarks.where((b) => b.type == filterType).toList();
  }

  Future<void> _deleteBookmark(BookmarkItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Bookmark'),
        content: Text('Hapus "${item.title}" dari bookmark?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await BookmarkManager.removeBookmark(item.id, item.type);
      await _loadBookmarks();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ Bookmark dihapus')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
      appBar: AppBar(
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
          'Bookmark Saya',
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
            onPressed: _loadBookmarks,
          ),
        ],
      ),
      body: Column(
        children: [
          // Filter Tabs
          Container(
            height: 60,
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: widget.isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: _filters.length,
              itemBuilder: (context, index) {
                final filter = _filters[index];
                final isSelected = filter['name'] == _selectedFilter;
                
                // Hitung jumlah bookmark per tipe
                int count = 0;
                if (filter['type'] == 'all') {
                  count = _bookmarks.length;
                } else {
                  count = _bookmarks.where((b) => b.type == filter['type']).length;
                }
                
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    avatar: Icon(
                      filter['icon'] as IconData,
                      size: 18,
                      color: isSelected
                          ? Colors.white
                          : (widget.isDark ? Colors.grey[400] : Colors.grey[600]),
                    ),
                    label: Text('${filter['name']} ($count)'),
                    selected: isSelected,
                    onSelected: (selected) {
                      setState(() => _selectedFilter = filter['name'] as String);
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

          // Bookmark List
          Expanded(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(color: Color(0xFF10B981)),
                  )
                : _filteredBookmarks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.bookmark_outline,
                              size: 80,
                              color: widget.isDark ? Colors.grey[700] : Colors.grey[300],
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Belum ada bookmark',
                              style: TextStyle(
                                fontSize: 16,
                                color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Simpan ayat atau doa favorit Anda',
                              style: TextStyle(
                                fontSize: 13,
                                color: widget.isDark ? Colors.grey[600] : Colors.grey[500],
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: _filteredBookmarks.length,
                        itemBuilder: (context, index) {
                          final bookmark = _filteredBookmarks[index];
                          return _buildBookmarkCard(bookmark);
                        },
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildBookmarkCard(BookmarkItem bookmark) {
    IconData icon;
    Color iconColor;
    Color bgColor;

    // Set icon dan warna berdasarkan tipe
    switch (bookmark.type) {
      case 'ayat':
        icon = Icons.menu_book_rounded;
        iconColor = const Color(0xFF7C3AED);
        bgColor = widget.isDark 
            ? const Color(0xFF7C3AED).withOpacity(0.2)
            : const Color(0xFFEDE9FE);
        break;
      case 'doa':
        icon = Icons.auto_awesome_rounded;
        iconColor = const Color(0xFF10B981);
        bgColor = widget.isDark
            ? const Color(0xFF10B981).withOpacity(0.2)
            : const Color(0xFFD1FAE5);
        break;
      case 'article':
        icon = Icons.article_rounded;
        iconColor = const Color(0xFF3B82F6);
        bgColor = widget.isDark
            ? const Color(0xFF3B82F6).withOpacity(0.2)
            : const Color(0xFFDBEAFE);
        break;
      default:
        icon = Icons.bookmark_rounded;
        iconColor = Colors.grey;
        bgColor = widget.isDark ? Colors.grey[800]! : Colors.grey[200]!;
    }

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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: bgColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bookmark.title,
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _formatDate(bookmark.savedAt),
                        style: TextStyle(
                          fontSize: 11,
                          color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () => _deleteBookmark(bookmark),
                  icon: const Icon(Icons.delete_outline, size: 20),
                  color: Colors.red[400],
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Arabic text (untuk ayat dan doa)
                if (bookmark.type == 'ayat' || bookmark.type == 'doa')
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: bgColor,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      bookmark.content,
                      textAlign: TextAlign.right,
                      style: TextStyle(
                        fontSize: 18,
                        height: 1.8,
                        color: iconColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                // Article content
                if (bookmark.type == 'article')
                  Text(
                    bookmark.content,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      color: widget.isDark ? Colors.grey[300] : Colors.grey[700],
                    ),
                  ),

                if (bookmark.translation != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? Colors.white.withOpacity(0.05)
                          : Colors.grey[50],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      bookmark.translation!,
                      style: TextStyle(
                        fontSize: 13,
                        color: widget.isDark ? Colors.grey[300] : Colors.grey[800],
                        height: 1.5,
                      ),
                    ),
                  ),
                ],

                // Metadata (untuk ayat - nomor surah dan ayat)
                if (bookmark.metadata != null && bookmark.type == 'ayat') ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: iconColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          'Surah ${bookmark.metadata!['surah_number']} : ${bookmark.metadata!['ayah_number']}',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: iconColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],

                // Metadata (untuk doa - kategori)
                if (bookmark.metadata != null && bookmark.type == 'doa') ...[
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: iconColor.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          bookmark.metadata!['category'] ?? 'Doa',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: iconColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      if (diff.inHours == 0) {
        return '${diff.inMinutes} menit yang lalu';
      }
      return '${diff.inHours} jam yang lalu';
    } else if (diff.inDays == 1) {
      return 'Kemarin';
    } else if (diff.inDays < 7) {
      return '${diff.inDays} hari yang lalu';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }
}