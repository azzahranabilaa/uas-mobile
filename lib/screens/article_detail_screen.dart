import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article_model.dart';

class ArticleDetailScreen extends StatefulWidget {
  final ArticleModel article;
  final bool isDark;
  
  const ArticleDetailScreen({
    super.key, 
    required this.article,
    this.isDark = false,
  });

  @override
  State<ArticleDetailScreen> createState() => _ArticleDetailScreenState();
}

class _ArticleDetailScreenState extends State<ArticleDetailScreen> {
  bool _bookmarked = false;

  @override
  void initState() {
    super.initState();
    _loadBookmark();
    _saveReadHistory();
  }

  Future<void> _loadBookmark() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('bookmarks') ?? [];
    if (!mounted) return;
    setState(() {
      _bookmarked = list.contains(widget.article.title);
    });
  }

  Future<void> _toggleBookmark() async {
    if (!mounted) return;
    
    final currentlyBookmarked = _bookmarked;
    final messenger = ScaffoldMessenger.of(context);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      final list = prefs.getStringList('bookmarks') ?? [];
      
      if (currentlyBookmarked) {
        list.remove(widget.article.title);
      } else {
        list.add(widget.article.title);
      }
      
      await prefs.setStringList('bookmarks', list);
      
      if (!mounted) return;
      setState(() => _bookmarked = !currentlyBookmarked);
      
      messenger.showSnackBar(
        SnackBar(
          content: Text(!currentlyBookmarked ? 'Ditandai sebagai favorit' : 'Dihapus dari favorit'),
          backgroundColor: widget.isDark ? const Color(0xFF374151) : null,
        ),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        SnackBar(
          content: const Text('Gagal menyimpan bookmark'),
          backgroundColor: widget.isDark ? const Color(0xFF374151) : null,
        ),
      );
    }
  }

  Future<void> _shareArticle() async {
    try {
      await Share.share('${widget.article.title}\n\n${widget.article.content}');
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('Gagal membagikan artikel'),
          backgroundColor: widget.isDark ? const Color(0xFF374151) : null,
        ),
      );
    }
  }

  Future<void> _saveReadHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final history = prefs.getStringList('read_history') ?? [];
      history.insert(0, '${widget.article.title}::${DateTime.now().toIso8601String()}');
      if (history.length > 50) {
        history.removeRange(50, history.length);
      }
      await prefs.setStringList('read_history', history);
    } catch (e) {
      // Silent failure
    }
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    
    return Scaffold(
      backgroundColor: widget.isDark ? const Color(0xFF111827) : Colors.white,
      appBar: AppBar(
        backgroundColor: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: Icon(
            Icons.arrow_back,
            color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
          ),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          'Detail Artikel',
          style: TextStyle(
            color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _bookmarked ? Icons.bookmark : Icons.bookmark_outline,
              color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            ),
            onPressed: _toggleBookmark,
          ),
          IconButton(
            icon: Icon(
              Icons.share,
              color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
            ),
            onPressed: () async {
              if (!mounted) return;
              final messenger = ScaffoldMessenger.of(context);
              try {
                await _shareArticle();
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: const Text('Artikel dibagikan'),
                    backgroundColor: widget.isDark ? const Color(0xFF374151) : null,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(
                  SnackBar(
                    content: const Text('Gagal membagikan artikel'),
                    backgroundColor: widget.isDark ? const Color(0xFF374151) : null,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Image Banner
            Container(
              width: double.infinity,
              height: 200,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFFEA580C).withAlpha((0.8 * 255).round()),
                    const Color(0xFFDC2626).withAlpha((0.8 * 255).round()),
                  ],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Center(
                child: Text(
                  article.image,
                  style: const TextStyle(fontSize: 64),
                ),
              ),
            ),
            const SizedBox(height: 20),
            
            // Category Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: widget.isDark
                    ? const Color(0xFFEA580C).withAlpha((0.2 * 255).round())
                    : const Color(0xFFFED7AA),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                article.category,
                style: TextStyle(
                  fontSize: 12,
                  color: widget.isDark ? const Color(0xFFFED7AA) : const Color(0xFFEA580C),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const SizedBox(height: 12),
            
            // Title
            Text(
              article.title,
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                height: 1.3,
              ),
            ),
            const SizedBox(height: 12),
            
            // Date
            Row(
              children: [
                Icon(
                  Icons.calendar_today,
                  size: 14,
                  color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
                ),
                const SizedBox(width: 6),
                Text(
                  article.date,
                  style: TextStyle(
                    color: widget.isDark ? Colors.grey[500] : Colors.grey[600],
                    fontSize: 13,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            
            // Divider
            Divider(
              color: widget.isDark ? Colors.grey[800] : Colors.grey[300],
            ),
            const SizedBox(height: 24),
            
            // Content
            Text(
              article.content,
              style: TextStyle(
                fontSize: 16,
                height: 1.8,
                color: widget.isDark ? Colors.grey[300] : const Color(0xFF374151),
              ),
            ),
            const SizedBox(height: 40),
            
            // Action Buttons
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _toggleBookmark,
                    icon: Icon(_bookmarked ? Icons.bookmark : Icons.bookmark_outline),
                    label: Text(_bookmarked ? 'Tersimpan' : 'Simpan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: widget.isDark 
                          ? const Color(0xFF374151) 
                          : Colors.grey[200],
                      foregroundColor: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: _shareArticle,
                    icon: const Icon(Icons.share),
                    label: const Text('Bagikan'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFEA580C),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}