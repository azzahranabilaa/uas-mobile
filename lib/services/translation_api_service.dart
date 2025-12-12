import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class TranslationApiService {
  static const String _baseUrl = 'https://api.mymemory.translated.net/get';
  static const String _cachePrefix = 'trans_cache_';

  static final Map<String, String> _languageCodes = {
    'en': 'en-US',
    'id': 'id-ID',
    'ar': 'ar-SA',
    'ms': 'ms-MY',
  };

  static final Map<String, Map<String, String>> _memoryCache = {};

  static Future<String> translate(String text, String targetLang) async {
    if (targetLang == 'id' || text.isEmpty) return text;

    if (_memoryCache[targetLang]?.containsKey(text) ?? false) {
      return _memoryCache[targetLang]![text]!;
    }

    final cacheKey = '$_cachePrefix${targetLang}_${text.hashCode}';
    final cached = await _getFromCache(cacheKey);
    if (cached != null) {
      _memoryCache[targetLang] ??= {};
      _memoryCache[targetLang]![text] = cached;
      return cached;
    }

    try {
      final apiLangCode = _languageCodes[targetLang] ?? targetLang;
      final url = Uri.parse(
        '$_baseUrl?q=${Uri.encodeComponent(text)}&langpair=id-ID|$apiLangCode'
      );
      
      final response = await http.get(url).timeout(
        const Duration(seconds: 5),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final translatedText = data['responseData']['translatedText'] as String;
        
        await _saveToCache(cacheKey, translatedText);
        
        _memoryCache[targetLang] ??= {};
        _memoryCache[targetLang]![text] = translatedText;
        
        return translatedText;
      }
    } catch (e) {
      print('Translation error: $e');
    }

    return text;
  }

  static Future<Map<String, String>> translateBatch(
    Map<String, String> texts,
    String targetLang,
  ) async {
    final results = <String, String>{};
    
    for (final entry in texts.entries) {
      results[entry.key] = await translate(entry.value, targetLang);
      await Future.delayed(const Duration(milliseconds: 100));
    }
    
    return results;
  }

  static Future<String?> _getFromCache(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(key);
    } catch (e) {
      return null;
    }
  }

  static Future<void> _saveToCache(String key, String value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(key, value);
    } catch (e) {
      print('Cache save error: $e');
    }
  }

  static Future<void> clearCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final keys = prefs.getKeys();
      for (final key in keys) {
        if (key.startsWith(_cachePrefix)) {
          await prefs.remove(key);
        }
      }
      _memoryCache.clear();
    } catch (e) {
      print('Clear cache error: $e');
    }
  }

  static Future<void> preloadCommonTranslations(String targetLang) async {
    if (targetLang == 'id') return;
    
    print('🔄 Preloading translations for: $targetLang');
    
    final commonTexts = {
      'Home': 'Home',
      'Al-Qur\'an': 'Al-Qur\'an',
      'Doa': 'Doa',
      'Kiblat': 'Kiblat',
      'Artikel': 'Artikel',
      'Profil': 'Profil',
      'Login': 'Login',
      'Keluar': 'Keluar',
      'Mode Guest': 'Mode Guest',
      'Login untuk sinkronisasi data & akses penuh': 'Login untuk sinkronisasi data & akses penuh',
      'Login Sekarang': 'Login Sekarang',
      'Data guest tidak tersimpan permanen': 'Data guest tidak tersimpan permanen',
      'Belum login': 'Belum login',
      'Surah Dibaca': 'Surah Dibaca',
      'Dzikir': 'Dzikir',
      'Doa Favorit': 'Doa Favorit',
      'Hari Streak': 'Hari Streak',
      'Bahasa': 'Bahasa',
      'Keluar dari Guest Mode': 'Keluar dari Guest Mode',
    };

    await translateBatch(commonTexts, targetLang);
    
    print('✅ Preload completed for: $targetLang');
  }

  static String getSync(String text, String targetLang) {
    if (targetLang == 'id') return text;
    return _memoryCache[targetLang]?[text] ?? text;
  }
}