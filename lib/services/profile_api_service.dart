import 'dart:convert';
import 'package:http/http.dart' as http;

class ProfileApiService {
  static const String _hadithApi = 'https://api.hadith.gading.dev';
  
  static const String _quranApi = 'https://api.quran.gading.dev/surah';
  
  static const String _aladhanApi = 'https://api.aladhan.com/v1';

  static const String _quotableApi = 'https://api.quotable.io';

  static const Duration _timeout = Duration(seconds: 5);

  /// Get Random Hadith dari Sahih Bukhari
  static Future<Map<String, dynamic>?> getRandomHadith() async {
    try {
      final response = await http
          .get(Uri.parse('$_hadithApi/bukhari/'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'text': data['data']['hadith_english'] ?? '',
          'narrator': data['data']['header'] ?? 'Sahih Bukhari',
          'number': data['data']['refno'] ?? '',
        };
      }
      return null;
    } catch (e) {
      print('Error fetching hadith: $e');
      return null;
    }
  }

  /// Get Random Ayah dari Al-Quran
  static Future<Map<String, dynamic>?> getRandomAyah() async {
    try {
      // Random surah antara 1-114
      final randomSurah = (DateTime.now().millisecondsSinceEpoch % 114) + 1;
      
      final response = await http
          .get(Uri.parse('$_quranApi/surah/$randomSurah'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final ayahs = data['data']['ayahs'] as List;
        
        if (ayahs.isEmpty) return null;
        
        final randomIndex = DateTime.now().second % ayahs.length;
        final randomAyah = ayahs[randomIndex];
        
        return {
          'text': randomAyah['text'] ?? '',
          'surah': data['data']['englishName'] ?? '',
          'surahArabic': data['data']['name'] ?? '',
          'ayahNumber': randomAyah['numberInSurah'] ?? 1,
          'surahNumber': randomSurah,
        };
      }
      return null;
    } catch (e) {
      print('Error fetching ayah: $e');
      return null;
    }
  }

  /// Get Inspirational Quote
  static Future<Map<String, dynamic>?> getQuoteOfDay() async {
    try {
      final response = await http
          .get(Uri.parse('$_quotableApi/random?tags=wisdom,inspirational'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'text': data['content'] ?? '',
          'author': data['author'] ?? 'Unknown',
        };
      }
      return null;
    } catch (e) {
      print('Error fetching quote: $e');
      return null;
    }
  }

  /// Get Prayer Times berdasarkan koordinat
  static Future<Map<String, dynamic>?> getPrayerTimes({
    required double latitude,
    required double longitude,
  }) async {
    try {
      final now = DateTime.now();
      final day = now.day.toString().padLeft(2, '0');
      final month = now.month.toString().padLeft(2, '0');
      final year = now.year;
      
      final url = '$_aladhanApi/timings/$day-$month-$year'
          '?latitude=$latitude&longitude=$longitude&method=2';
      
      final response = await http
          .get(Uri.parse(url))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final timings = data['data']['timings'] as Map<String, dynamic>;
        
        return {
          'Fajr': timings['Fajr'],
          'Dhuhr': timings['Dhuhr'],
          'Asr': timings['Asr'],
          'Maghrib': timings['Maghrib'],
          'Isha': timings['Isha'],
          'Sunrise': timings['Sunrise'],
        };
      }
      return null;
    } catch (e) {
      print('Error fetching prayer times: $e');
      return null;
    }
  }

  /// Get Asmaul Husna (99 Names of Allah)
  static Future<List<Map<String, dynamic>>?> getAsmaulHusna() async {
    try {
      final response = await http
          .get(Uri.parse('$_aladhanApi/asmaAlHusna'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final names = data['data'] as List;
        
        return names.map((item) => {
          'number': item['number'],
          'name': item['name'],
          'transliteration': item['transliteration'],
          'meaning': item['en']['meaning'],
        }).toList();
      }
      return null;
    } catch (e) {
      print('Error fetching Asmaul Husna: $e');
      return null;
    }
  }

  /// Get Hijri Date (Islamic Calendar)
  static Future<Map<String, dynamic>?> getHijriDate() async {
    try {
      final now = DateTime.now();
      final day = now.day.toString().padLeft(2, '0');
      final month = now.month.toString().padLeft(2, '0');
      final year = now.year;
      
      final response = await http
          .get(Uri.parse('$_aladhanApi/gToH/$day-$month-$year'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final hijri = data['data']['hijri'];
        
        return {
          'day': hijri['day'],
          'month': hijri['month']['en'],
          'monthAr': hijri['month']['ar'],
          'year': hijri['year'],
          'weekday': hijri['weekday']['en'],
          'weekdayAr': hijri['weekday']['ar'],
          'designation': hijri['designation']['abbreviated'],
        };
      }
      return null;
    } catch (e) {
      print('Error fetching Hijri date: $e');
      return null;
    }
  }

  /// Get Quran Statistics
  static Future<Map<String, dynamic>?> getQuranStats() async {
    try {
      final response = await http
          .get(Uri.parse('$_quranApi/meta'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'totalSurahs': data['data']['surahs']['count'] ?? 114,
          'totalAyahs': data['data']['ayahs']['count'] ?? 6236,
          'totalSajdas': data['data']['sajdas']['count'] ?? 14,
        };
      }
      return null;
    } catch (e) {
      print('Error fetching Quran stats: $e');
      return null;
    }
  }

  /// Get Surah Detail
  static Future<Map<String, dynamic>?> getSurahDetail(int surahNumber) async {
    try {
      final response = await http
          .get(Uri.parse('$_quranApi/surah/$surahNumber'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final surah = data['data'];
        
        return {
          'number': surah['number'],
          'name': surah['name'],
          'englishName': surah['englishName'],
          'englishNameTranslation': surah['englishNameTranslation'],
          'revelationType': surah['revelationType'],
          'numberOfAyahs': surah['numberOfAyahs'],
          'ayahs': surah['ayahs'],
        };
      }
      return null;
    } catch (e) {
      print('Error fetching surah detail: $e');
      return null;
    }
  }

  /// Get Next Prayer Time
  static Future<Map<String, dynamic>?> getNextPrayer(
    Map<String, dynamic> prayerTimes,
  ) async {
    try {
      final now = DateTime.now();
      final prayerNames = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
      
      for (var prayerName in prayerNames) {
        final prayerTimeStr = prayerTimes[prayerName] as String;
        final parts = prayerTimeStr.split(':');
        final prayerTime = DateTime(
          now.year,
          now.month,
          now.day,
          int.parse(parts[0]),
          int.parse(parts[1]),
        );
        
        if (prayerTime.isAfter(now)) {
          final difference = prayerTime.difference(now);
          return {
            'name': prayerName,
            'time': prayerTimeStr,
            'remainingHours': difference.inHours,
            'remainingMinutes': difference.inMinutes % 60,
          };
        }
      }
      
      // Jika sudah lewat Isha, next prayer adalah Fajr besok
      final fajrTimeStr = prayerTimes['Fajr'] as String;
      final parts = fajrTimeStr.split(':');
      final fajrTomorrow = DateTime(
        now.year,
        now.month,
        now.day + 1,
        int.parse(parts[0]),
        int.parse(parts[1]),
      );
      final difference = fajrTomorrow.difference(now);
      
      return {
        'name': 'Fajr',
        'time': fajrTimeStr,
        'remainingHours': difference.inHours,
        'remainingMinutes': difference.inMinutes % 60,
      };
    } catch (e) {
      print('Error calculating next prayer: $e');
      return null;
    }
  }

  /// Test API Connection
  static Future<bool> testConnection() async {
    try {
      final response = await http
          .get(Uri.parse('$_aladhanApi/meta'))
          .timeout(const Duration(seconds: 5));
      return response.statusCode == 200;
    } catch (e) {
      print('Connection test failed: $e');
      return false;
    }
  }
}