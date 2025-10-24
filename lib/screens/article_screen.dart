import 'package:flutter/material.dart';
import '../services/article_service.dart';
import 'article_detail_screen.dart';

class ArticleScreen extends StatefulWidget {
  final bool isDark;
  const ArticleScreen({super.key, this.isDark = false});

  @override
  State<ArticleScreen> createState() => _ArticleScreenState();
}

class _ArticleScreenState extends State<ArticleScreen> {
  String _selectedCategory = 'Semua';
  final List<String> _categories = ['Semua', 'Ibadah', 'Akhlak', 'Fiqih', 'Muamalah'];

  @override
  Widget build(BuildContext context) {
    final articles = ArticleService.getArticles();
    final filteredArticles = _selectedCategory == 'Semua'
        ? articles
        : articles.where((a) => a.category == _selectedCategory).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Artikel Islami'),
        backgroundColor: widget.isDark ? const Color(0xFF9A3412) : const Color(0xFFEA580C),
        elevation: 0,
      ),
      body: SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF9A3412) : const Color(0xFFFED7AA),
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
                    color: widget.isDark ? const Color(0xFFFED7AA) : const Color(0xFFEA580C),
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
                  child: Material(
                    color: Colors.transparent,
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
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 16),

          // Articles List
          ...filteredArticles.map((article) => Container(
            margin: const EdgeInsets.only(bottom: 12),
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha((0.05 * 255).round()),
                  blurRadius: 10,
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  height: 120,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        const Color(0xFFEA580C).withAlpha((0.8 * 255).round()),
                        const Color(0xFFDC2626).withAlpha((0.8 * 255).round()),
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
                                  ? const Color(0xFFEA580C).withAlpha((0.2 * 255).round())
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
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (_) => ArticleDetailScreen(article: article)),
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
                                    color: widget.isDark ? const Color(0xFFFED7AA) : const Color(0xFFEA580C),
                                    fontWeight: FontWeight.w600,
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
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )),
        ],
      ),
    ),
    );
  }
}
