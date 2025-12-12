// ============================================
// FILE 2: lib/models/doa_model.dart
// Buat file baru ini
// ============================================

class DoaModel {
  final String id;
  final String title;
  final String arabic;
  final String latin;
  final String translation;
  final String category;

  DoaModel({
    required this.id,
    required this.title,
    required this.arabic,
    required this.latin,
    required this.translation,
    required this.category,
  });

  factory DoaModel.fromJson(Map<String, dynamic> json) {
    return DoaModel(
      id: json['id']?.toString() ?? '',
      title: json['doa'] ?? json['title'] ?? '',
      arabic: json['ayat'] ?? json['arabic'] ?? '',
      latin: json['latin'] ?? '',
      translation: json['artinya'] ?? json['translation'] ?? '',
      category: json['category'] ?? 'Lainnya',
    );
  }
}