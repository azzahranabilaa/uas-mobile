// lib/screens/article_screen.dart
import 'package:flutter/material.dart';
import '../services/article_api_service.dart';
import '../services/bookmark_manager.dart';
import '../models/article_model.dart';
import 'article_detail_screen.dart';

class ArticleScreen extends StatefulWidget {
  final bool isDark;
  const ArticleScreen({super.key, this.isDark = false});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  String _selectedCategory = 'Semua';
  final List<String> _categories = ['Semua', 'Hadits', 'Ibadah', 'Akhlak', 'Fiqih', 'Muamalah'];
  List<ArticleModel> _articles = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadArticles();
  }

  Future<void> _loadArticles() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final articles = await ArticleApiService.getArticles();
      if (mounted) {
        setState(() {
          _articles = articles;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'Gagal memuat artikel';
          _isLoading = false;
        });
      }
    }
  }

  List<ArticleModel> get _filteredArticles {
    if (_selectedCategory == 'Semua') {
      return _articles;
    }
    return _articles.where((a) => a.category == _selectedCategory).toList();
  }

  // ✅ TAMBAH: Toggle bookmark artikel
  Future<void> _toggleArticleBookmark(ArticleModel article) async {
    final bookmark = BookmarkItem(
      id: article.id,
      type: 'article',
      title: article.title,
      content: article.content,
      translation: null,
      savedAt: DateTime.now(),
      metadata: {
        'category': article.category,
        'image': article.image,
        'date': article.date,
      },
    );

    final isBookmarked = await BookmarkManager.isBookmarked(article.id, 'article');
    
    if (isBookmarked) {
      await BookmarkManager.removeBookmark(article.id, 'article');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Artikel dihapus dari bookmark'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    } else {
      await BookmarkManager.addBookmark(bookmark);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('✅ Artikel disimpan ke bookmark'),
            duration: Duration(seconds: 2),
          ),
        );
      }
    }
    
    setState(() {}); // Refresh UI
  }

  @override
  Widget build(BuildContext context) {
    final isFromNavigation = ModalRoute.of(context)?.canPop ?? false;

    return Scaffold(
      backgroundColor: widget.isDark ? const Color(0xFF111827) : const Color(0xFFF9FAFB),
      appBar: isFromNavigation ? AppBar(
        backgroundColor: widget.isDark ? const Color(0xFF111827) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Artikel Islami',
          style: TextStyle(
            color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
      ) : null,
      body: RefreshIndicator(
        onRefresh: _loadArticles,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // HEADER
              Container(
                decoration: BoxDecoration(
                  color: widget.isDark 
                      ? const Color(0xFFEA580C).withOpacity(0.2)
                      : const Color(0xFFFED7AA),
                  borderRadius: BorderRadius.circular(16),
                ),
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    Icon(
                      Icons.article_rounded,
                      color: widget.isDark ? const Color(0xFFFED7AA) : const Color(0xFFEA580C),
                      size: 32,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Artikel Islami',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Baca & Pelajari Islam',
                      style: TextStyle(
                        fontSize: 13,
                        color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              
              // Category Filter
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: _categories.length,
                  itemBuilder: (context, index) {
                    final category = _categories[index];
                    final isSelected = category == _selectedCategory;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: FilterChip(
                        label: Text(category),
                        selected: isSelected,
                        onSelected: (selected) {
                          setState(() => _selectedCategory = category);
                        },
                        backgroundColor: widget.isDark ? const Color(0xFF374151) : Colors.white,
                        selectedColor: widget.isDark ? const Color(0xFFEA580C) : const Color(0xFFFED7AA),
                        labelStyle: TextStyle(
                          color: isSelected
                              ? (widget.isDark ? Colors.white : const Color(0xFFEA580C))
                              : (widget.isDark ? Colors.grey[400] : Colors.grey[700]),
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // Loading State
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                ),

              // Error State
              if (_error != null && !_isLoading)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.error_outline,
                          size: 48,
                          color: widget.isDark ? Colors.grey[600] : Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _error!,
                          style: TextStyle(
                            color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: _loadArticles,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFEA580C),
                            foregroundColor: Colors.white,
                          ),
                          child: const Text('Coba Lagi'),
                        ),
                      ],
                    ),
                  ),
                ),

              // Articles List
              if (!_isLoading && _error == null)
                ..._filteredArticles.map((article) => FutureBuilder<bool>(
                  future: BookmarkManager.isBookmarked(article.id, 'article'),
                  builder: (context, snapshot) {
                    final isBookmarked = snapshot.data ?? false;
                    
                    return Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 10,
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                height: 120,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      const Color(0xFFEA580C).withOpacity(0.8),
                                      const Color(0xFFDC2626).withOpacity(0.8),
                                    ],
                                  ),
                                  borderRadius: const BorderRadius.only(
                                    topLeft: Radius.circular(16),
                                    topRight: Radius.circular(16),
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    article.image,
                                    style: const TextStyle(fontSize: 48),
                                  ),
                                ),
                              ),
                              // ✅ BOOKMARK BUTTON
                              Positioned(
                                top: 8,
                                right: 8,
                                child: Material(
                                  color: Colors.white.withOpacity(0.9),
                                  borderRadius: BorderRadius.circular(20),
                                  child: InkWell(
                                    onTap: () => _toggleArticleBookmark(article),
                                    borderRadius: BorderRadius.circular(20),
                                    child: Padding(
                                      padding: const EdgeInsets.all(8),
                                      child: Icon(
                                        isBookmarked ? Icons.bookmark : Icons.bookmark_outline,
                                        color: isBookmarked 
                                            ? const Color(0xFFEA580C) 
                                            : Colors.grey[700],
                                        size: 20,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                      decoration: BoxDecoration(
                                        color: widget.isDark
                                            ? const Color(0xFFEA580C).withOpacity(0.2)
                                            : const Color(0xFFFED7AA),
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        article.category,
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: widget.isDark ? const Color(0xFFFED7AA) : const Color(0xFFEA580C),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                    const Spacer(),
                                    Text(
                                      article.date,
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  article.title,
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  article.content,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                                    height: 1.5,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                InkWell(
                                  onTap: () {
                                    Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => ArticleDetailScreen(article: article),
                                      ),
                                    );
                                  },
                                  borderRadius: BorderRadius.circular(8),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          'Baca Selengkapnya',
                                          style: TextStyle(
                                            fontSize: 13,
                                            fontWeight: FontWeight.w600,
                                            color: widget.isDark ? const Color(0xFFFED7AA) : const Color(0xFFEA580C),
                                          ),
                                        ),
                                        const SizedBox(width: 4),
                                        Icon(
                                          Icons.arrow_forward,
                                          size: 14,
                                          color: widget.isDark ? const Color(0xFFFED7AA) : const Color(0xFFEA580C),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                )),

              // Empty State
              if (!_isLoading && _error == null && _filteredArticles.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.all(40),
                    child: Column(
                      children: [
                        Icon(
                          Icons.article_outlined,
                          size: 64,
                          color: widget.isDark ? Colors.grey[600] : Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Tidak ada artikel',
                          style: TextStyle(
                            fontSize: 16,
                            color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}