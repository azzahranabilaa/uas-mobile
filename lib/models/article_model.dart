// lib/models/article_model.dart
class ArticleModel {
  final String id;  // ✅ TAMBAH ID untuk bookmark
  final String title;
  final String category;
  final String content;
  final String image;
  final String date;

  ArticleModel({
    String? id,  // ID opsional, akan di-generate otomatis
    required this.title,
    required this.category,
    required this.content,
    required this.image,
    required this.date,
  }) : id = id ?? '${title.hashCode}_${date.hashCode}';  // Generate ID unik

  // Convert to JSON (untuk bookmark)
  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'category': category,
    'content': content,
    'image': image,
    'date': date,
  };

  // Create from JSON
  factory ArticleModel.fromJson(Map<String, dynamic> json) {
    return ArticleModel(
      id: json['id'],
      title: json['title'],
      category: json['category'],
      content: json['content'],
      image: json['image'],
      date: json['date'],
    );
  }
}
// ============================================
// // models/article_model.dart
// // ============================================
// class ArticleModel {
//   final String title;
//   final String category;
//   final String content;
//   final String image;
//   final String date;

//   ArticleModel({
//     required this.title,
//     required this.category,
//     required this.content,
//     required this.image,
//     required this.date,
//   });
// }