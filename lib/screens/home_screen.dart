import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../services/prayer_api_service.dart';
import '../services/auth_service.dart';
import '../models/prayer_time_model.dart';
import '../widgets/translated_text.dart';
import '../providers/language_provider.dart';
import 'quran_screen.dart';
import 'doa_screen.dart';
import 'kiblat_screen.dart';
import 'article_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDark;
  
  const HomeScreen({
    super.key, 
    this.isDark = false,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _currentTime = DateTime.now();
  late Timer _timer;
  PrayerTimeModel? _prayerTimes;
  bool _isLoading = false;
  String? _errorMessage;
  String _location = 'Malang, Jawa Timur';
  bool _isFromCache = false;
  late HijriCalendar _hijriDate;
  late DateTime _selectedGregorian;
  
  String _username = 'User';
  bool _isGuest = false;

  // Cache keys
  static const String _cacheKeyPrayerTimes = 'cached_prayer_times';
  static const String _cacheKeyLocation = 'cached_location';
  static const String _cacheKeyDate = 'cached_date';

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedGregorian = DateTime(now.year, now.month, now.day);
    _hijriDate = HijriCalendar.fromDate(_selectedGregorian);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (mounted) {
        setState(() => _currentTime = DateTime.now());
      }
    });
    _loadUserData();
    _initializePrayerTimes();
  }

  Future<void> _loadUserData() async {
    try {
      final userData = await AuthService.getUserData();
      final isGuest = await AuthService.isGuest();
      
      if (mounted) {
        setState(() {
          _username = userData['username'] ?? 'User';
          _isGuest = isGuest;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _username = 'User';
          _isGuest = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  // ✅ LOAD CACHE FIRST, THEN UPDATE IN BACKGROUND
  Future<void> _initializePrayerTimes() async {
    // 1. Load dari cache dulu (instant display)
    await _loadFromCache();
    
    // 2. Check apakah perlu update (jika hari berbeda atau belum ada cache)
    final prefs = await SharedPreferences.getInstance();
    final cachedDate = prefs.getString(_cacheKeyDate);
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    
    if (cachedDate != today || _prayerTimes == null) {
      // 3. Update di background (tanpa blocking UI)
      _loadPrayerTimesInBackground();
    }
  }

  // ✅ LOAD FROM CACHE (INSTANT)
  Future<void> _loadFromCache() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedPrayerData = prefs.getString(_cacheKeyPrayerTimes);
      final cachedLocation = prefs.getString(_cacheKeyLocation);
      
      if (cachedPrayerData != null) {
        final jsonData = json.decode(cachedPrayerData);
        if (mounted) {
          setState(() {
            _prayerTimes = PrayerTimeModel.fromJson(jsonData);
            _location = cachedLocation ?? 'Malang, Jawa Timur';
            _isFromCache = true;
            _errorMessage = null;
          });
          print('✅ Loaded from cache: $_location');
        }
      } else {
        // Fallback ke default times jika tidak ada cache
        print('📌 No cache found, using default times');
        _setDefaultPrayerTimes();
      }
    } catch (e) {
      print('❌ Error loading cache: $e');
      _setDefaultPrayerTimes();
    }
  }

  // ✅ SET DEFAULT PRAYER TIMES (MALANG)
  void _setDefaultPrayerTimes() {
    if (mounted) {
      setState(() {
        final today = DateTime.now();
        _prayerTimes = PrayerTimeModel(
          fajr: '04:30',
          dhuhr: '11:50',
          asr: '15:10',
          maghrib: '17:55',
          isha: '19:05',
          date: DateFormat('dd-MM-yyyy').format(today),
          hijriDate: '${_hijriDate.hDay} ${_hijriDate.longMonthName} ${_hijriDate.hYear}',
        );
        _location = 'Malang, Jawa Timur (Default)';
        _isFromCache = true;
      });
      print('✅ Default prayer times set');
    }
  }

  // ✅ UPDATE IN BACKGROUND
  Future<void> _loadPrayerTimesInBackground() async {
    try {
      double latitude = -7.9666;
      double longitude = 112.6326;
      String locationName = 'Malang, Jawa Timur';

      // Try to get current location (with timeout)
      try {
        LocationPermission permission = await Geolocator.checkPermission();
        if (permission == LocationPermission.denied) {
          permission = await Geolocator.requestPermission();
        }

        if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
          Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 5),
          );
          latitude = position.latitude;
          longitude = position.longitude;
          locationName = 'Lokasi Anda';
        }
      } catch (e) {
        print('⚠️ Location error: $e');
      }

      // Fetch prayer times with timeout
      print('🔄 Fetching prayer times in background...');
      final prayerTimes = await PrayerApiService.getPrayerTimes(latitude, longitude)
          .timeout(const Duration(seconds: 10));

      // Save to cache
      await _saveToCache(prayerTimes, locationName);

      if (mounted) {
        setState(() {
          _prayerTimes = prayerTimes;
          _location = locationName;
          _errorMessage = null;
          _isFromCache = false;
        });
        print('✅ Prayer times updated successfully in background');
      }
    } catch (e) {
      print('⚠️ Background update error: $e');
      // Keep using cached/default data, don't show error
      if (_prayerTimes == null && mounted) {
        print('📌 No cached data, setting default times');
        _setDefaultPrayerTimes();
      } else {
        print('📌 Keeping cached/default data');
      }
    }
  }

  // ✅ MANUAL REFRESH (DENGAN LOADING INDICATOR)
  Future<void> _loadPrayerTimes() async {
    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      double latitude = -7.9666;
      double longitude = 112.6326;
      String locationName = 'Malang, Jawa Timur';

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        try {
          Position position = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 5),
          );
          latitude = position.latitude;
          longitude = position.longitude;
          locationName = 'Lokasi Anda';
        } catch (e) {
          print('⚠️ Error getting location: $e');
        }
      }

      final prayerTimes = await PrayerApiService.getPrayerTimes(latitude, longitude)
          .timeout(const Duration(seconds: 10));

      await _saveToCache(prayerTimes, locationName);

      if (mounted) {
        setState(() {
          _prayerTimes = prayerTimes;
          _location = locationName;
          _isLoading = false;
          _errorMessage = null;
          _isFromCache = false;
        });
      }
    } catch (e) {
      print('❌ Error loading prayer times: $e');
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'Gagal memuat jadwal sholat. Tap untuk coba lagi.';
        });
      }
    }
  }

  // ✅ SAVE TO CACHE
  Future<void> _saveToCache(PrayerTimeModel prayerTimes, String location) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      
      // Save using the exact structure that PrayerTimeModel.fromJson expects
      final cacheData = {
        'data': {
          'timings': {
            'Fajr': prayerTimes.fajr,
            'Dhuhr': prayerTimes.dhuhr,
            'Asr': prayerTimes.asr,
            'Maghrib': prayerTimes.maghrib,
            'Isha': prayerTimes.isha,
          },
          'date': {
            'gregorian': {
              'date': prayerTimes.date,
            },
            'hijri': {
              'day': _hijriDate.hDay.toString(),
              'month': {
                'en': _hijriDate.longMonthName,
              },
              'year': _hijriDate.hYear.toString(),
            },
          },
        }
      };
      
      await prefs.setString(_cacheKeyPrayerTimes, json.encode(cacheData));
      await prefs.setString(_cacheKeyLocation, location);
      await prefs.setString(_cacheKeyDate, today);
      
      print('✅ Cache saved successfully');
    } catch (e) {
      print('❌ Error saving cache: $e');
    }
  }

  bool _isPrayerPassed(String prayerTime) {
    try {
      final now = DateTime.now();
      final timeParts = prayerTime.split(':');
      final prayerDateTime = DateTime(
        now.year,
        now.month,
        now.day,
        int.parse(timeParts[0]),
        int.parse(timeParts[1]),
      );
      return now.isAfter(prayerDateTime);
    } catch (e) {
      return false;
    }
  }

  String _getNextPrayer() {
    if (_prayerTimes == null) return '';
    
    final now = DateTime.now();
    final prayers = [
      {'name': 'Subuh', 'time': _prayerTimes!.fajr},
      {'name': 'Dzuhur', 'time': _prayerTimes!.dhuhr},
      {'name': 'Ashar', 'time': _prayerTimes!.asr},
      {'name': 'Maghrib', 'time': _prayerTimes!.maghrib},
      {'name': 'Isya', 'time': _prayerTimes!.isha},
    ];

    for (var prayer in prayers) {
      if (!_isPrayerPassed(prayer['time']!)) {
        return prayer['name']!;
      }
    }
    return 'Subuh';
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.watch<LanguageProvider>();

    final hijriMonth = [
      lang.t('Muharram'),
      lang.t('Safar'),
      lang.t('Rabiul Awal'),
      lang.t('Rabiul Akhir'),
      lang.t('Jumadil Awal'),
      lang.t('Jumadil Akhir'),
      lang.t('Rajab'),
      lang.t('Syaban'),
      lang.t('Ramadan'),
      lang.t('Syawal'),
      lang.t('Dzulqadah'),
      lang.t('Dzulhijjah'),
    ];

    return Material(
      color: Colors.transparent,
      child: RefreshIndicator(
        onRefresh: () async {
          await _loadPrayerTimes();
          await _loadUserData();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              
              // ================= HEADER =================
              Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.isDark
                        ? [const Color(0xFF064E3B), const Color(0xFF115E59)]
                        : [const Color(0xFF059669), const Color(0xFF14B8A6)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(24),
                ),
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'السَّلاَمُ عَلَيْكُمْ',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _isGuest
                          ? lang.t('Assalamu\'alaikum, Guest 🌙')
                          : '${lang.t('Assalamu\'alaikum')}, $_username 🌙',
                      style: const TextStyle(
                        color: Color(0xFFD1FAE5),
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      DateFormat('HH:mm:ss').format(_currentTime),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(_currentTime)} • '
                      '${_hijriDate.hDay} ${hijriMonth[_hijriDate.hMonth - 1]} ${_hijriDate.hYear} H',
                      style: const TextStyle(
                        color: Color(0xFFD1FAE5),
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ================= KALENDER HIJRIYAH =================
              Container(
                decoration: BoxDecoration(
                  color: widget.isDark ? const Color(0xFF7C3AED).withAlpha(40) : const Color(0xFFEDE9FE),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: widget.isDark ? const Color(0xFF7C3AED) : const Color(0xFFA78BFA),
                    width: 2,
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        color: widget.isDark ? const Color(0xFF7C3AED) : const Color(0xFFA78BFA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            '${_hijriDate.hDay}',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            hijriMonth[_hijriDate.hMonth - 1].substring(0, 3),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),

                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          TranslatedText(
                            'Kalender Hijriyah',
                            style: TextStyle(
                              fontSize: 12,
                              color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  '${_hijriDate.hDay} '
                                  '${hijriMonth[_hijriDate.hMonth - 1]} '
                                  '${_hijriDate.hYear} H',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    color: widget.isDark
                                        ? Colors.white
                                        : const Color(0xFF1F2937),
                                  ),
                                ),
                              ),
                              Row(
                                children: [
                                  IconButton(
                                    icon: const Icon(Icons.chevron_left, color: Color(0xFF7C3AED)),
                                    onPressed: () => _changeHijriByDays(-1),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.calendar_today, color: Color(0xFF7C3AED)),
                                    onPressed: _pickGregorianDate,
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.chevron_right, color: Color(0xFF7C3AED)),
                                    onPressed: () => _changeHijriByDays(1),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              // ================= QUOTE =================
              Container(
                decoration: BoxDecoration(
                  color: widget.isDark ? const Color(0xFF1F2937) : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(16),
                  border: Border(
                    left: BorderSide(
                      color: widget.isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
                      width: 4,
                    ),
                  ),
                ),
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Icon(
                      Icons.star,
                      color: widget.isDark ? const Color(0xFFFBBF24) : const Color(0xFFD97706),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TranslatedText(
                        '"Sesungguhnya bersama kesulitan ada kemudahan. (QS. Al-Insyirah: 6)"',
                        style: TextStyle(
                          color: widget.isDark ? Colors.grey[300] : const Color(0xFF374151),
                          fontSize: 13,
                          fontStyle: FontStyle.italic,
                          height: 1.5,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // ================= JADWAL SHOLAT =================
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const TranslatedText(
                        'Jadwal Sholat Hari Ini',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          Icon(
                            Icons.location_on,
                            size: 14,
                            color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _location,
                            style: TextStyle(
                              fontSize: 12,
                              color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                            ),
                          ),
                          if (_isFromCache) ...[
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: widget.isDark 
                                    ? Colors.blue.withOpacity(0.2)
                                    : Colors.blue.withOpacity(0.1),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: Text(
                                'Tersimpan',
                                style: TextStyle(
                                  fontSize: 9,
                                  color: widget.isDark ? Colors.blue[300] : Colors.blue[700],
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ],
                  ),
                  if (_isLoading)
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  else if (_errorMessage != null)
                    IconButton(
                      icon: const Icon(Icons.refresh, color: Colors.red),
                      onPressed: _loadPrayerTimes,
                      tooltip: 'Coba lagi',
                    )
                  else
                    IconButton(
                      icon: Icon(
                        Icons.refresh,
                        color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                      onPressed: _loadPrayerTimes,
                      tooltip: 'Refresh',
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // ============ LIST WAKTU SHOLAT ============
              if (_errorMessage != null)
                GestureDetector(
                  onTap: _loadPrayerTimes,
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.red.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.red.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Gagal Memuat Jadwal',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.red,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                _errorMessage!,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.red.withOpacity(0.8),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(Icons.refresh, color: Colors.red),
                      ],
                    ),
                  ),
                )
              else if (_prayerTimes != null)
                Column(
                  children: [
                    _buildPrayerTime(context, lang.t('Subuh'), _prayerTimes!.fajr, Icons.wb_twilight),
                    _buildPrayerTime(context, lang.t('Dzuhur'), _prayerTimes!.dhuhr, Icons.wb_sunny),
                    _buildPrayerTime(context, lang.t('Ashar'), _prayerTimes!.asr, Icons.wb_cloudy),
                    _buildPrayerTime(context, lang.t('Maghrib'), _prayerTimes!.maghrib, Icons.wb_twilight),
                    _buildPrayerTime(context, lang.t('Isya'), _prayerTimes!.isha, Icons.nightlight_round),
                  ],
                ),

              const SizedBox(height: 28),

              // ================= FITUR LENGKAP =================
              const TranslatedText(
                'Fitur Utama',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildFeatureCardWithBackground(
                      title: lang.t('Al-Qur\'an'),
                      icon: Icons.menu_book,
                      color: const Color(0xFF3B82F6),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const QuranScreen()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildFeatureCardWithBackground(
                      title: lang.t('Doa'),
                      icon: Icons.menu_book_outlined,
                      color: const Color(0xFF10B981),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const DoaScreen()),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              Row(
                children: [
                  Expanded(
                    child: _buildFeatureCardWithBackground(
                      title: lang.t('Kiblat'),
                      icon: Icons.explore,
                      color: const Color(0xFFF59E0B),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const KiblatScreen()),
                        );
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: _buildFeatureCardWithBackground(
                      title: lang.t('Artikel'),
                      icon: Icons.article,
                      color: const Color(0xFF6366F1),
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const ArticleScreen()),
                        );
                      },
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCardWithBackground({
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 120,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(
              backgroundColor: color.withOpacity(0.2),
              radius: 28,
              child: Icon(icon, size: 30, color: color),
            ),
            const SizedBox(height: 10),
            TranslatedText(
              title,
              style: TextStyle(
                color: color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            )
          ],
        ),
      ),
    );
  }

  Widget _buildPrayerTime(BuildContext context, String name, String time, IconData icon) {
    final isPassed = _isPrayerPassed(time);
    final isNext = !isPassed && name == _getNextPrayer();
    final isDark = widget.isDark;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2937) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: [
          BoxShadow(
            color: isDark ? Colors.black12 : Colors.grey.shade300,
            blurRadius: 4,
            offset: const Offset(0, 2),
          )
        ],
        border: Border.all(
          color: isNext
              ? (isDark ? const Color(0xFF10B981) : const Color(0xFF059669))
              : (isPassed
                  ? (isDark ? Colors.green.withOpacity(0.3) : Colors.greenAccent)
                  : Colors.transparent),
          width: isNext ? 2 : 1.6,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: isNext
                  ? (isDark ? const Color(0xFF10B981).withOpacity(0.2) : const Color(0xFF059669).withOpacity(0.1))
                  : (isPassed
                      ? Colors.green.withOpacity(0.1)
                      : (isDark ? Colors.grey[800] : Colors.grey[100])),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(
              icon,
              color: isNext
                  ? (isDark ? const Color(0xFF10B981) : const Color(0xFF059669))
                  : (isPassed ? Colors.green : (isDark ? Colors.grey[400] : Colors.grey[600])),
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: 15,
                    color: isDark ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                if (isNext)
                  Text(
                    'Selanjutnya',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? const Color(0xFF10B981) : const Color(0xFF059669),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
              ],
            ),
          ),
          Row(
            children: [
              Text(
                time,
                style: TextStyle(
                  fontSize: 16,
                  color: isNext
                      ? (isDark ? const Color(0xFF10B981) : const Color(0xFF059669))
                      : (isPassed ? Colors.green : (isDark ? Colors.white : Colors.black87)),
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              if (isPassed)
                Icon(
                  Icons.check_circle,
                  color: Colors.green,
                  size: 18,
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _changeHijriByDays(int days) {
    setState(() {
      _selectedGregorian = _selectedGregorian.add(Duration(days: days));
      _hijriDate = HijriCalendar.fromDate(_selectedGregorian);
    });
  }

  Future<void> _pickGregorianDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedGregorian,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedGregorian = picked;
        _hijriDate = HijriCalendar.fromDate(picked);
      });
    }
  }
}