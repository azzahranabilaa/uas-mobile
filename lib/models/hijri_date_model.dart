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
// models/hijri_date_model.dart
// ============================================
class HijriDateModel {
  final int day;
  final int month;
  final int year;
  final String monthName;
  final String weekDay;

  HijriDateModel({
    required this.day,
    required this.month,
    required this.year,
    required this.monthName,
    required this.weekDay,
  });

  factory HijriDateModel.fromJson(Map<String, dynamic> json) {
    return HijriDateModel(
      day: int.parse(json['day']),
      month: json['month']['number'],
      year: int.parse(json['year']),
      monthName: json['month']['en'],
      weekDay: json['weekday']['en'],
    );
  }

  // Daftar nama bulan Hijriyah dalam Bahasa Indonesia
  static List<String> getMonthNames() {
    return [
      'Muharram',
      'Safar',
      'Rabi\'ul Awal',
      'Rabi\'ul Akhir',
      'Jumadil Awal',
      'Jumadil Akhir',
      'Rajab',
      'Sya\'ban',
      'Ramadan',
      'Syawal',
      'Dzulqa\'dah',
      'Dzulhijjah',
    ];
  }

  // Get nama bulan dalam Bahasa Indonesia
  String getMonthNameIndo() {
    return getMonthNames()[month - 1];
  }

  // Format tanggal lengkap
  String getFullDate() {
    return '$day ${getMonthNameIndo()} $year H';
  }

  // Format tanggal singkat
  String getShortDate() {
    final monthShort = getMonthNameIndo().substring(0, 3);
    return '$day $monthShort $year H';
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
