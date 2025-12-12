import 'dart:convert';
import 'package:http/http.dart' as http;

class QuranApiService {
  static const String baseUrl = 'https://api.quran.gading.dev/surah';
  

  // Ambil daftar surah
  static Future<List<dynamic>?> getSurahList() async {
    try {
      final url = Uri.parse('$baseUrl/surat');
      final res = await http.get(url);
      
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        // API equran.id return: { "code": 200, "message": "success", "data": [...] }
        return data['data'] as List<dynamic>;
      }
      return null;
    } catch (e) {
      print('Error getting surah list: $e');
      return null;
    }
  }

  // Ambil detail surah (ayat, terjemahan, tafsir)
  static Future<Map<String, dynamic>?> getSurahDetail(int nomor) async {
    try {
      final url = Uri.parse('$baseUrl/surat/$nomor');
      final res = await http.get(url);
      
      if (res.statusCode == 200) {
        final data = jsonDecode(res.body);
        // Return data.data yang berisi info surah + ayat
        return data['data'] as Map<String, dynamic>;
      }
      return null;
    } catch (e) {
      print('Error getting surah detail: $e');
      return null;
    }
  }
}