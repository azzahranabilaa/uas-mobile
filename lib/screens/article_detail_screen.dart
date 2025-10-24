import 'package:flutter/material.dart';
import 'package:share_plus/share_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/article_model.dart';

class ArticleDetailScreen extends StatefulWidget {
  final ArticleModel article;
  const ArticleDetailScreen({super.key, required this.article});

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
    
    // Store current state and get messenger before async operations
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
        SnackBar(content: Text(!currentlyBookmarked ? 'Ditandai sebagai favorit' : 'Dihapus dari favorit')),
      );
    } catch (e) {
      if (!mounted) return;
      messenger.showSnackBar(
        const SnackBar(content: Text('Gagal menyimpan bookmark')),
      );
    }
  }

  Future<void> _shareArticle() async {
    try {
      await SharePlus.instance.share(ShareParams(text: '${widget.article.title}\n\n${widget.article.content}'));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Gagal membagikan artikel')),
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
      // Silent failure for read history - not critical to user experience
    }
  }

  @override
  Widget build(BuildContext context) {
    final article = widget.article;
    return Scaffold(
      appBar: AppBar(
        title: Text(article.title),
        actions: [
          IconButton(
            icon: Icon(_bookmarked ? Icons.bookmark : Icons.bookmark_outline),
            onPressed: _toggleBookmark,
          ),
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: () async {
              if (!mounted) return;
              final messenger = ScaffoldMessenger.of(context);
              try {
                await _shareArticle();
                if (!mounted) return;
                messenger.showSnackBar(const SnackBar(content: Text('Artikel dibagikan')));
              } catch (e) {
                if (!mounted) return;
                messenger.showSnackBar(const SnackBar(content: Text('Gagal membagikan artikel')));
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 160,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange.shade400, Colors.red.shade400],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Center(child: Text(article.image, style: const TextStyle(fontSize: 40))),
            ),
            const SizedBox(height: 12),
            Text(
              article.category,
              style: TextStyle(color: Colors.orange.shade700, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            Text(
              article.title,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              article.date,
              style: const TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 16),
            Text(
              article.content,
              style: const TextStyle(fontSize: 16, height: 1.6),
            ),
          ],
        ),
      ),
    );
  }
}

