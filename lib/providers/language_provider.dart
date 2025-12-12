import 'package:flutter/material.dart';
import '../services/user_stats_manager.dart';
import '../services/translation_api_service.dart';

class LanguageProvider extends ChangeNotifier {
  String _currentLanguage = 'id';
  bool _isLoading = false;

  String get currentLanguage => _currentLanguage;
  bool get isLoading => _isLoading;

  /// Load bahasa dari storage dan preload
  Future<void> loadLanguage() async {
    print('📱 Loading language...');
    
    final lang = await UserStatsManager.getPreferredLanguage();
    _currentLanguage = lang ?? 'id';
    
    print('📱 Current language: $_currentLanguage');
    
    // Preload jika bukan Indonesia
    if (_currentLanguage != 'id') {
      _isLoading = true;
      notifyListeners();
      
      await TranslationApiService.preloadCommonTranslations(_currentLanguage);
      
      _isLoading = false;
    }
    
    notifyListeners();
    print('✅ Language loaded');
  }

  /// Set bahasa baru
  Future<void> setLanguage(String languageCode) async {
    print('🔄 Changing language to: $languageCode');
    
    _isLoading = true;
    notifyListeners();
    
    _currentLanguage = languageCode;
    await UserStatsManager.setPreferredLanguage(languageCode);
    
    // Preload translations
    if (languageCode != 'id') {
      await TranslationApiService.preloadCommonTranslations(languageCode);
    }
    
    _isLoading = false;
    notifyListeners();
    
    print('✅ Language changed to: $languageCode');
  }

  /// Translate dengan API (async)
  Future<String> translate(String text) async {
    if (_currentLanguage == 'id') return text;
    return await TranslationApiService.translate(text, _currentLanguage);
  }

  /// Translate synchronous (dari cache)
  String t(String text) {
    if (_currentLanguage == 'id') return text;
    return TranslationApiService.getSync(text, _currentLanguage);
  }

  // Shortcut untuk common texts
  String get home => t('Home');
  String get quran => t('Al-Qur\'an');
  String get doa => t('Doa');
  String get kiblat => t('Kiblat');
  String get article => t('Artikel');
  String get profile => t('Profil');
  String get login => t('Login');
  String get logout => t('Keluar');
  String get search => t('Cari');
  String get loading => t('Memuat');
  String get save => t('Simpan');
  String get cancel => t('Batal');
  String get delete => t('Hapus');
  String get edit => t('Edit');
}