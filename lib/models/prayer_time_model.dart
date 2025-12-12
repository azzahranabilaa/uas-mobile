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
    try {
      // Validasi struktur JSON
      if (json['data'] == null) {
        throw Exception('Missing "data" field in API response');
      }
      
      final data = json['data'];
      
      if (data['timings'] == null) {
        throw Exception('Missing "timings" field in API response');
      }
      
      final timings = data['timings'];
      
      // Helper function untuk membersihkan waktu (remove timezone)
      String cleanTime(dynamic time) {
        if (time == null) return '00:00';
        return time.toString().split(' ').first.trim();
      }
      
      // Parse hijri date dengan fallback
      String parseHijriDate() {
        try {
          if (data['date'] == null || data['date']['hijri'] == null) {
            return 'Unknown Date';
          }
          
          final hijri = data['date']['hijri'];
          final day = hijri['day']?.toString() ?? '1';
          final month = hijri['month']?['en']?.toString() ?? 'Unknown';
          final year = hijri['year']?.toString() ?? '1446';
          
          return '$day $month $year';
        } catch (e) {
          print('Error parsing hijri date: $e');
          return 'Unknown Date';
        }
      }
      
      // Parse gregorian date dengan fallback
      String parseGregorianDate() {
        try {
          if (data['date'] == null || data['date']['gregorian'] == null) {
            return DateTime.now().toString().split(' ')[0];
          }
          
          return data['date']['gregorian']['date']?.toString() ?? 
                 DateTime.now().toString().split(' ')[0];
        } catch (e) {
          print('Error parsing gregorian date: $e');
          return DateTime.now().toString().split(' ')[0];
        }
      }

      return PrayerTimeModel(
        fajr: cleanTime(timings['Fajr']),
        dhuhr: cleanTime(timings['Dhuhr']),
        asr: cleanTime(timings['Asr']),
        maghrib: cleanTime(timings['Maghrib']),
        isha: cleanTime(timings['Isha']),
        date: parseGregorianDate(),
        hijriDate: parseHijriDate(),
      );
    } catch (e) {
      print('❌ Error in PrayerTimeModel.fromJson: $e');
      print('📦 JSON received: $json');
      throw Exception('Failed to parse prayer times: $e');
    }
  }

  // Untuk debugging
  @override
  String toString() {
    return 'PrayerTimeModel(\n'
        '  Fajr: $fajr,\n'
        '  Dhuhr: $dhuhr,\n'
        '  Asr: $asr,\n'
        '  Maghrib: $maghrib,\n'
        '  Isha: $isha,\n'
        '  Date: $date,\n'
        '  Hijri: $hijriDate\n'
        ')';
  }

  // Convert to JSON (jika perlu untuk penyimpanan lokal)
  Map<String, dynamic> toJson() {
    return {
      'fajr': fajr,
      'dhuhr': dhuhr,
      'asr': asr,
      'maghrib': maghrib,
      'isha': isha,
      'date': date,
      'hijriDate': hijriDate,
    };
  }
}

// // ============================================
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