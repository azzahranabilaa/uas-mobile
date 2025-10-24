class PrayerTimeModel {
  final String fajr;
  final String dhuhr;
  final String asr;
  final String maghrib;
  final String isha;
  final String date;
  final String hijriDate;

  PrayerTimeModel({
    required this.fajr,
    required this.dhuhr,
    required this.asr,
    required this.maghrib,
    required this.isha,
    required this.date,
    required this.hijriDate,
  });

  factory PrayerTimeModel.fromJson(Map<String, dynamic> json) {
    return PrayerTimeModel(
      fajr: json['data']['timings']['Fajr'],
      dhuhr: json['data']['timings']['Dhuhr'],
      asr: json['data']['timings']['Asr'],
      maghrib: json['data']['timings']['Maghrib'],
      isha: json['data']['timings']['Isha'],
      date: json['data']['date']['gregorian']['date'],
      hijriDate: '${json['data']['date']['hijri']['day']} ${json['data']['date']['hijri']['month']['en']} ${json['data']['date']['hijri']['year']}',
    );
  }
}

// ============================================
// models/article_model.dart
// ============================================
class ArticleModel {
  final String title;
  final String category;
  final String content;
  final String image;
  final String date;

  ArticleModel({
    required this.title,
    required this.category,
    required this.content,
    required this.image,
    required this.date,
  });
}

