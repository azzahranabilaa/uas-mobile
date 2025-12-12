import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

/// Model untuk Bookmark Item
class BookmarkItem {
  final String id;
  final String type; // 'surah', 'dua', 'ayah', 'hadits', 'dhikr'
  final String title;
  final String content;
  final String? translation;
  final DateTime savedAt;
  final Map<String, dynamic>? metadata;

  BookmarkItem({
    required this.id,
    required this.type,
    required this.title,
    required this.content,
    this.translation,
    required this.savedAt,
    this.metadata,
  });

  /// Convert to JSON
  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type,
    'title': title,
    'content': content,
    'translation': translation,
    'savedAt': savedAt.toIso8601String(),
    'metadata': metadata,
  };

  /// Create from JSON
  factory BookmarkItem.fromJson(Map<String, dynamic> json) {
    return BookmarkItem(
      id: json['id'] as String,
      type: json['type'] as String,
      title: json['title'] as String,
      content: json['content'] as String,
      translation: json['translation'] as String?,
      savedAt: DateTime.parse(json['savedAt'] as String),
      metadata: json['metadata'] as Map<String, dynamic>?,
    );
  }

  /// Copy with new values
  BookmarkItem copyWith({
    String? id,
    String? type,
    String? title,
    String? content,
    String? translation,
    DateTime? savedAt,
    Map<String, dynamic>? metadata,
  }) {
    return BookmarkItem(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      content: content ?? this.content,
      translation: translation ?? this.translation,
      savedAt: savedAt ?? this.savedAt,
      metadata: metadata ?? this.metadata,
    );
  }
}

/// Manager untuk mengelola Bookmarks
class BookmarkManager {
  static const String _bookmarksKey = 'user_bookmarks_v1';

  /// Ambil semua bookmarks
  static Future<List<BookmarkItem>> getAllBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? bookmarksJson = prefs.getString(_bookmarksKey);
      
      if (bookmarksJson == null || bookmarksJson.isEmpty) {
        return [];
      }

      final List<dynamic> decoded = json.decode(bookmarksJson);
      return decoded
          .map((item) => BookmarkItem.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      print('Error loading bookmarks: $e');
      return [];
    }
  }

  /// Ambil bookmarks berdasarkan tipe
  static Future<List<BookmarkItem>> getBookmarksByType(String type) async {
    try {
      final allBookmarks = await getAllBookmarks();
      return allBookmarks
          .where((item) => item.type.toLowerCase() == type.toLowerCase())
          .toList();
    } catch (e) {
      print('Error getting bookmarks by type: $e');
      return [];
    }
  }

  /// Tambah bookmark baru
  static Future<bool> addBookmark(BookmarkItem item) async {
    try {
      final bookmarks = await getAllBookmarks();
      
      // Cek apakah sudah ada bookmark dengan id dan type yang sama
      final exists = bookmarks.any(
        (b) => b.id == item.id && b.type == item.type,
      );
      
      if (exists) {
        print('Bookmark already exists');
        return false;
      }

      // Tambah bookmark baru
      bookmarks.add(item);
      await _saveBookmarks(bookmarks);
      
      print('Bookmark added successfully');
      return true;
    } catch (e) {
      print('Error adding bookmark: $e');
      return false;
    }
  }

  /// Hapus bookmark
  static Future<bool> removeBookmark(String id, String type) async {
    try {
      final bookmarks = await getAllBookmarks();
      
      // Hapus bookmark yang sesuai
      final initialLength = bookmarks.length;
      bookmarks.removeWhere((item) => item.id == id && item.type == type);
      
      if (bookmarks.length == initialLength) {
        print('Bookmark not found');
        return false;
      }

      await _saveBookmarks(bookmarks);
      print('Bookmark removed successfully');
      return true;
    } catch (e) {
      print('Error removing bookmark: $e');
      return false;
    }
  }

  /// Cek apakah item sudah di-bookmark
  static Future<bool> isBookmarked(String id, String type) async {
    try {
      final bookmarks = await getAllBookmarks();
      return bookmarks.any((item) => item.id == id && item.type == type);
    } catch (e) {
      print('Error checking bookmark: $e');
      return false;
    }
  }

  /// Toggle bookmark (add jika belum ada, remove jika sudah ada)
  static Future<bool> toggleBookmark(BookmarkItem item) async {
    try {
      final isBookmarked = await BookmarkManager.isBookmarked(
        item.id,
        item.type,
      );
      
      if (isBookmarked) {
        return await removeBookmark(item.id, item.type);
      } else {
        return await addBookmark(item);
      }
    } catch (e) {
      print('Error toggling bookmark: $e');
      return false;
    }
  }

  /// Hapus semua bookmarks
  static Future<bool> clearAllBookmarks() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_bookmarksKey);
      print('All bookmarks cleared');
      return true;
    } catch (e) {
      print('Error clearing bookmarks: $e');
      return false;
    }
  }

  /// Hitung total bookmarks
  static Future<int> getBookmarkCount() async {
    try {
      final bookmarks = await getAllBookmarks();
      return bookmarks.length;
    } catch (e) {
      print('Error getting bookmark count: $e');
      return 0;
    }
  }

  /// Hitung bookmarks per tipe
  static Future<Map<String, int>> getBookmarkCountByType() async {
    try {
      final bookmarks = await getAllBookmarks();
      final Map<String, int> counts = {};
      
      for (var bookmark in bookmarks) {
        final type = bookmark.type;
        counts[type] = (counts[type] ?? 0) + 1;
      }
      
      return counts;
    } catch (e) {
      print('Error getting bookmark count by type: $e');
      return {};
    }
  }

  /// Search bookmarks berdasarkan query
  static Future<List<BookmarkItem>> searchBookmarks(String query) async {
    try {
      if (query.isEmpty) return await getAllBookmarks();
      
      final bookmarks = await getAllBookmarks();
      final lowercaseQuery = query.toLowerCase();
      
      return bookmarks.where((item) {
        return item.title.toLowerCase().contains(lowercaseQuery) ||
            item.content.toLowerCase().contains(lowercaseQuery) ||
            (item.translation?.toLowerCase().contains(lowercaseQuery) ?? false);
      }).toList();
    } catch (e) {
      print('Error searching bookmarks: $e');
      return [];
    }
  }

  /// Sort bookmarks
  static Future<List<BookmarkItem>> getSortedBookmarks({
    String sortBy = 'date', // 'date', 'title', 'type'
    bool ascending = false,
  }) async {
    try {
      final bookmarks = await getAllBookmarks();
      
      bookmarks.sort((a, b) {
        int comparison;
        
        switch (sortBy) {
          case 'title':
            comparison = a.title.compareTo(b.title);
            break;
          case 'type':
            comparison = a.type.compareTo(b.type);
            break;
          case 'date':
          default:
            comparison = a.savedAt.compareTo(b.savedAt);
            break;
        }
        
        return ascending ? comparison : -comparison;
      });
      
      return bookmarks;
    } catch (e) {
      print('Error sorting bookmarks: $e');
      return [];
    }
  }

  /// Export bookmarks as JSON string
  static Future<String> exportBookmarks() async {
    try {
      final bookmarks = await getAllBookmarks();
      final jsonList = bookmarks.map((item) => item.toJson()).toList();
      return json.encode(jsonList);
    } catch (e) {
      print('Error exporting bookmarks: $e');
      return '[]';
    }
  }

  /// Import bookmarks from JSON string
  static Future<bool> importBookmarks(String jsonString) async {
    try {
      final List<dynamic> decoded = json.decode(jsonString);
      final newBookmarks = decoded
          .map((item) => BookmarkItem.fromJson(item as Map<String, dynamic>))
          .toList();
      
      final existingBookmarks = await getAllBookmarks();
      
      // Merge without duplicates
      for (var newBookmark in newBookmarks) {
        final exists = existingBookmarks.any(
          (b) => b.id == newBookmark.id && b.type == newBookmark.type,
        );
        
        if (!exists) {
          existingBookmarks.add(newBookmark);
        }
      }
      
      await _saveBookmarks(existingBookmarks);
      print('Bookmarks imported successfully');
      return true;
    } catch (e) {
      print('Error importing bookmarks: $e');
      return false;
    }
  }

  /// Private: Save bookmarks to SharedPreferences
  static Future<void> _saveBookmarks(List<BookmarkItem> bookmarks) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonList = bookmarks.map((item) => item.toJson()).toList();
      final jsonString = json.encode(jsonList);
      await prefs.setString(_bookmarksKey, jsonString);
    } catch (e) {
      print('Error saving bookmarks: $e');
      throw Exception('Failed to save bookmarks');
    }
  }

  /// Get recent bookmarks (last N items)
  static Future<List<BookmarkItem>> getRecentBookmarks({int limit = 10}) async {
    try {
      final bookmarks = await getSortedBookmarks(
        sortBy: 'date',
        ascending: false,
      );
      return bookmarks.take(limit).toList();
    } catch (e) {
      print('Error getting recent bookmarks: $e');
      return [];
    }
  }
}