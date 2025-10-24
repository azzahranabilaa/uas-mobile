import 'dart:async';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:hijri/hijri_calendar.dart';
import 'package:intl/intl.dart';
import '../services/prayer_api_service.dart';
import '../models/prayer_time_model.dart';
import 'quran_screen.dart';
import 'doa_screen.dart';
import 'kiblat_screen.dart';
import 'article_screen.dart';

class HomeScreen extends StatefulWidget {
  final bool isDark;
  const HomeScreen({super.key, this.isDark = false});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  DateTime _currentTime = DateTime.now();
  late Timer _timer;
  PrayerTimeModel? _prayerTimes;
  bool _isLoading = true;
  String _location = 'Mengambil lokasi...';
  late HijriCalendar _hijriDate;
  // Keep a corresponding Gregorian date for easier date picking
  late DateTime _selectedGregorian;

  @override
  void initState() {
    super.initState();
  final now = DateTime.now();
  _selectedGregorian = DateTime(now.year, now.month, now.day);
  _hijriDate = HijriCalendar.fromDate(_selectedGregorian);
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() => _currentTime = DateTime.now());
    });
    _loadPrayerTimes();
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  Future<void> _loadPrayerTimes() async {
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        final prayerTimes = await PrayerApiService.getPrayerTimes(
          position.latitude,
          position.longitude,
        );

        setState(() {
          _prayerTimes = prayerTimes;
          _location = 'Lokasi Anda';
          _isLoading = false;
        });
      } else {
        // Default ke Malang jika tidak ada izin
        final prayerTimes = await PrayerApiService.getPrayerTimes(-7.9666, 112.6326);
        setState(() {
          _prayerTimes = prayerTimes;
          _location = 'Malang, Jawa Timur';
          _isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        _location = 'Gagal memuat lokasi';
        _isLoading = false;
      });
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

  @override
  Widget build(BuildContext context) {
    final hijriMonth = [
      'Muharram', 'Safar', 'Rabi\'ul Awal', 'Rabi\'ul Akhir',
      'Jumadil Awal', 'Jumadil Akhir', 'Rajab', 'Sya\'ban',
      'Ramadan', 'Syawal', 'Dzulqa\'dah', 'Dzulhijjah'
    ];

    return RefreshIndicator(
      onRefresh: _loadPrayerTimes,
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header Card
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
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF059669).withAlpha((0.3 * 255).round()),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(24),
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
                  const Text(
                    'Assalamu\'alaikum, Azzahra 🌙',
                    style: TextStyle(
                      color: Color(0xFFD1FAE5),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 20),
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
                    '${DateFormat('EEEE, dd MMMM yyyy', 'id_ID').format(_currentTime)} • ${_hijriDate.hDay} ${hijriMonth[_hijriDate.hMonth - 1]} ${_hijriDate.hYear} H',
                    style: const TextStyle(
                      color: Color(0xFFD1FAE5),
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: Color(0xFFD1FAE5), size: 16),
                      const SizedBox(width: 4),
                      Text(
                        _location,
                        style: const TextStyle(
                          color: Color(0xFFD1FAE5),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Kalender Hijriyah Card
            Container(
              decoration: BoxDecoration(
                color: widget.isDark ? const Color(0xFF7C3AED).withAlpha((0.2 * 255).round()) : const Color(0xFFEDE9FE),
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
                        Text(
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
                                '${_hijriDate.hDay} ${hijriMonth[_hijriDate.hMonth - 1]} ${_hijriDate.hYear} H',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                                ),
                              ),
                            ),
                            Row(
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.chevron_left, color: Color(0xFF7C3AED)),
                                  onPressed: () => _changeHijriByDays(-1),
                                  tooltip: 'Sebelumnya',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.calendar_today, color: Color(0xFF7C3AED)),
                                  onPressed: _pickGregorianDate,
                                  tooltip: 'Pilih tanggal',
                                ),
                                IconButton(
                                  icon: const Icon(Icons.chevron_right, color: Color(0xFF7C3AED)),
                                  onPressed: () => _changeHijriByDays(1),
                                  tooltip: 'Berikutnya',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // removed duplicate calendar icon (picker is available in the controls)
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Quote Card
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
                    child: Text(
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

            // Prayer Times Section
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Jadwal Sholat Hari Ini',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                if (_isLoading)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
              ],
            ),
            const SizedBox(height: 12),

            if (_prayerTimes != null) ...[
              Row(
                children: [
                  _buildPrayerTime('Subuh', _prayerTimes!.fajr, _isPrayerPassed(_prayerTimes!.fajr)),
                  const SizedBox(width: 8),
                  _buildPrayerTime('Dzuhur', _prayerTimes!.dhuhr, _isPrayerPassed(_prayerTimes!.dhuhr)),
                  const SizedBox(width: 8),
                  _buildPrayerTime('Ashar', _prayerTimes!.asr, _isPrayerPassed(_prayerTimes!.asr)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  _buildPrayerTime('Maghrib', _prayerTimes!.maghrib, _isPrayerPassed(_prayerTimes!.maghrib)),
                  const SizedBox(width: 8),
                  _buildPrayerTime('Isya', _prayerTimes!.isha, _isPrayerPassed(_prayerTimes!.isha)),
                  const SizedBox(width: 8),
                  const Spacer(),
                ],
              ),
            ] else if (!_isLoading) ...[
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    'Gagal memuat jadwal sholat',
                    style: TextStyle(
                      color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                ),
              ),
            ],

            const SizedBox(height: 20),

            // Feature Cards
            Row(
              children: [
                Expanded(
                  child: _buildFeatureCard(
                    'Al-Qur\'an',
                    'Baca & Tadarus',
                    Icons.menu_book_rounded,
                    [const Color(0xFF9333EA), const Color(0xFF7C3AED)],
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const QuranScreen())),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFeatureCard(
                    'Doa & Dzikir',
                    'Pengingat Harian',
                    Icons.favorite_rounded,
                    [const Color(0xFFF43F5E), const Color(0xFFE11D48)],
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const DoaScreen())),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildFeatureCard(
                    'Arah Kiblat',
                    'Kompas Digital',
                    Icons.explore_rounded,
                    [const Color(0xFF0891B2), const Color(0xFF0E7490)],
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const KiblatScreen())),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildFeatureCard(
                    'Artikel',
                    'Baca & Pelajari',
                    Icons.article_rounded,
                    [const Color(0xFFEA580C), const Color(0xFFDC2626)],
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ArticleScreen())),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Change Hijri date by adding days (positive or negative)
  void _changeHijriByDays(int deltaDays) {
    setState(() {
      // Use date-only arithmetic to avoid timezone/hour issues
      final current = DateTime(_selectedGregorian.year, _selectedGregorian.month, _selectedGregorian.day);
      final newGregorian = current.add(Duration(days: deltaDays));
      _selectedGregorian = DateTime(newGregorian.year, newGregorian.month, newGregorian.day);
      _hijriDate = HijriCalendar.fromDate(_selectedGregorian);
    });
  }

  Future<void> _pickGregorianDate() async {
    if (!mounted) return;
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedGregorian,
      firstDate: DateTime(1900),
      lastDate: DateTime(2100),
    );
    if (picked != null && mounted) {
      setState(() {
        // Normalize to date-only (midnight) to avoid timezone offsets
        final normalized = DateTime(picked.year, picked.month, picked.day);
        _selectedGregorian = normalized;
        _hijriDate = HijriCalendar.fromDate(normalized);
      });
    }
  }

  Widget _buildPrayerTime(String name, String time, bool passed) {
    return Expanded(
      child: Container(
        decoration: BoxDecoration(
          color: passed
              ? (widget.isDark ? const Color(0xFF374151) : const Color(0xFFF3F4F6))
              : (widget.isDark ? const Color(0xFF065F46) : const Color(0xFFD1FAE5)),
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Column(
          children: [
            Text(
              name,
              style: TextStyle(
                fontSize: 11,
                color: passed
                    ? (widget.isDark ? Colors.grey[500] : Colors.grey[500])
                    : (widget.isDark ? const Color(0xFFD1FAE5) : const Color(0xFF065F46)),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              time.substring(0, 5),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: passed
                    ? (widget.isDark ? Colors.grey[600] : Colors.grey[600])
                    : (widget.isDark ? Colors.white : const Color(0xFF065F46)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureCard(String title, String subtitle, IconData icon, List<Color> colors, {VoidCallback? onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.isDark
              ? [colors[0].withAlpha((0.6 * 255).round()), colors[1].withAlpha((0.6 * 255).round())]
              : colors,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colors[0].withAlpha((0.3 * 255).round()),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.white, size: 28),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
      ),
    );
  }
}
