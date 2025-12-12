import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'dart:math' as math;
import 'package:flutter_compass/flutter_compass.dart';
import 'dart:async';
import 'package:shared_preferences/shared_preferences.dart';
import '../utils/qibla.dart';

class KiblatScreen extends StatefulWidget {
  final bool isDark;
  const KiblatScreen({super.key, this.isDark = false});

  @override
  State<KiblatScreen> createState() => _KiblatScreenState();
}

class _KiblatScreenState extends State<KiblatScreen> with SingleTickerProviderStateMixin {
  double _qiblaDirection = 294.0;
  bool _isLoading = true;
  String _location = 'Mengambil lokasi...';
  String? _error;
  Map<String, dynamic>? _selectedRegion;
  double? _deviceHeading;
  StreamSubscription<CompassEvent>? _compassSub;
  final double _headingSmoothing = 0.15;
  bool _hasCompassService = true;
  Timer? _cycleTimer;
  bool _isCycling = false;
  int _cycleIndex = 0;
  bool _userSelected = false;
  double? _compassAccuracy;
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;

  final List<Map<String, dynamic>> _regions = [
    {'name': 'Malang, Jawa Timur', 'lat': -7.983908, 'lon': 112.621391},
    {'name': 'Jakarta', 'lat': -6.208763, 'lon': 106.845599},
    {'name': 'Surabaya', 'lat': -7.257472, 'lon': 112.752088},
    {'name': 'Bandung', 'lat': -6.917464, 'lon': 107.619123},
    {'name': 'Yogyakarta', 'lat': -7.795580, 'lon': 110.369490},
    {'name': 'London', 'lat': 51.507351, 'lon': -0.127758},
    {'name': 'New York', 'lat': 40.712776, 'lon': -74.005974},
    {'name': 'Tokyo', 'lat': 35.676193, 'lon': 139.650311},
  ];

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.1).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );
    _listenToCompass();
    _restoreSelectedRegion().then((_) {
      if (!_userSelected) {
        _loadQiblaDirection();
      }
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _compassSub?.cancel();
    _cycleTimer?.cancel();
    super.dispose();
  }

  Future<void> _restoreSelectedRegion() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('selected_region_name');
    if (name != null) {
      if (name == 'Lokasi Anda') {
        await _loadQiblaDirection();
      } else {
        final found = _regions.firstWhere((r) => r['name'] == name,
            orElse: () => _regions.first);
        setState(() {
          _selectedRegion = found;
          _qiblaDirection = calculateQiblaDirection(found['lat'], found['lon']);
          _location = found['name'];
          _userSelected = true;
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _listenToCompass() async {
    try {
      final hasService =
          await FlutterCompass.events?.isEmpty.then((empty) => !empty) ?? false;
      setState(() {
        _hasCompassService = hasService;
        if (!hasService) {
          _error = 'Sensor kompas tidak tersedia pada perangkat ini';
        }
      });

      if (hasService) {
        _compassSub = FlutterCompass.events?.listen((CompassEvent event) {
          if (event.heading != null) {
            final raw = event.heading!;
            final smoothed = _deviceHeading == null
                ? raw
                : (_headingSmoothing * raw) +
                    ((1 - _headingSmoothing) * _deviceHeading!);
            setState(() {
              _deviceHeading = smoothed;
              _compassAccuracy = event.accuracy;
              _error = null;
            });
          } else {
            setState(() {
              _error = 'Tidak dapat membaca sensor kompas';
            });
          }
        });
      }
    } catch (e) {
      setState(() {
        _hasCompassService = false;
        _error = 'Gagal mengakses sensor kompas';
      });
    }
  }

  Future<void> _loadQiblaDirection() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _error = 'Layanan lokasi tidak aktif';
          _isLoading = false;
        });
        return;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          setState(() {
            _error = 'Izin lokasi ditolak';
            _isLoading = false;
          });
          return;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        setState(() {
          _error =
              'Izin lokasi ditolak permanen. Aktifkan di pengaturan perangkat';
          _isLoading = false;
        });
        return;
      }

      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        final dir =
            calculateQiblaDirection(position.latitude, position.longitude);
        setState(() {
          _qiblaDirection = dir;
          _selectedRegion = {
            'name': 'Lokasi Anda',
            'lat': position.latitude,
            'lon': position.longitude
          };
          _location = 'Lokasi Anda';
          _isLoading = false;
          _error = null;
        });
      }
    } catch (e) {
      setState(() {
        _location = 'Gagal memuat lokasi';
        _error = 'Terjadi kesalahan saat mengakses lokasi';
        _isLoading = false;
      });
    }
  }

  Future<void> _onRegionSelected(String? name) async {
    if (name == null) return;
    if (name == 'Lokasi Anda') {
      await _loadQiblaDirection();
      if (!mounted) return;
      setState(() {
        _userSelected = true;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_region_name', 'Lokasi Anda');
      return;
    }

    final found = _regions.firstWhere((r) => r['name'] == name,
        orElse: () => _regions.first);
    final dir = calculateQiblaDirection(found['lat'], found['lon']);

    if (!mounted) return;
    setState(() {
      _selectedRegion = found;
      _qiblaDirection = dir;
      _location = found['name'];
      _cycleIndex = _regions.indexOf(found);
      _userSelected = true;
    });

    if (_isCycling) {
      _cycleTimer?.cancel();
      setState(() {
        _isCycling = false;
      });
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_region_name', found['name']);
  }

  void _toggleCycle() {
    if (_isCycling) {
      _cycleTimer?.cancel();
      setState(() {
        _isCycling = false;
      });
      return;
    }

    setState(() {
      _isCycling = true;
      _cycleIndex = 0;
      _userSelected = false;
    });
    _cycleTimer = Timer.periodic(const Duration(milliseconds: 2500), (t) {
      final next = _regions[_cycleIndex % _regions.length];
      final dir = calculateQiblaDirection(next['lat'], next['lon']);
      setState(() {
        _selectedRegion = next;
        _qiblaDirection = dir;
        _location = next['name'];
        _cycleIndex++;
      });
    });
  }

  String _getDirectionName(double degree) {
    if (degree >= 337.5 || degree < 22.5) return 'Utara';
    if (degree >= 22.5 && degree < 67.5) return 'Timur Laut';
    if (degree >= 67.5 && degree < 112.5) return 'Timur';
    if (degree >= 112.5 && degree < 157.5) return 'Tenggara';
    if (degree >= 157.5 && degree < 202.5) return 'Selatan';
    if (degree >= 202.5 && degree < 247.5) return 'Barat Daya';
    if (degree >= 247.5 && degree < 292.5) return 'Barat';
    return 'Barat Laut';
  }

  @override
  Widget build(BuildContext context) {
    final isFromNavigation = ModalRoute.of(context)?.canPop ?? false;

    return Scaffold(
      backgroundColor:
          widget.isDark ? const Color(0xFF111827) : const Color(0xFFF9FAFB),
      appBar: isFromNavigation
          ? AppBar(
              backgroundColor:
                  widget.isDark ? const Color(0xFF111827) : Colors.white,
              elevation: 0,
              leading: IconButton(
                icon: Icon(
                  Icons.arrow_back,
                  color: widget.isDark
                      ? Colors.white
                      : const Color(0xFF1F2937),
                ),
                onPressed: () => Navigator.pop(context),
              ),
              title: Text(
                'Arah Kiblat',
                style: TextStyle(
                  color: widget.isDark
                      ? Colors.white
                      : const Color(0xFF1F2937),
                  fontWeight: FontWeight.bold,
                  fontSize: 18,
                ),
              ),
            )
          : null,
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // ✨ HEADER MODERN
            if (!isFromNavigation)
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: widget.isDark
                        ? [const Color(0xFF115E59), const Color(0xFF14B8A6)]
                        : [const Color(0xFF14B8A6), const Color(0xFF10B981)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF14B8A6).withOpacity(0.3),
                      blurRadius: 20,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.explore_rounded,
                        color: Colors.white,
                        size: 28,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Arah Kiblat',
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on,
                                size: 14,
                                color: Colors.white70,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  _location,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.white70,
                                  ),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            if (!isFromNavigation) const SizedBox(height: 24),

            // ✨ LOCATION CONTROLS
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: widget.isDark
                    ? const Color(0xFF1F2937)
                    : Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: widget.isDark
                      ? const Color(0xFF374151)
                      : const Color(0xFFE5E7EB),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: Column(
                children: [
                  // Dropdown
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      color: widget.isDark
                          ? const Color(0xFF374151)
                          : const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _selectedRegion != null
                          ? _selectedRegion!['name'] as String
                          : null,
                      underline: const SizedBox.shrink(),
                      hint: const Text('Pilih wilayah / lokasi'),
                      icon: const Icon(Icons.arrow_drop_down),
                      items: [
                        const DropdownMenuItem(
                            value: 'Lokasi Anda',
                            child: Text('📍 Lokasi Anda')),
                        ..._regions.map((r) => DropdownMenuItem(
                            value: r['name'] as String,
                            child: Text(r['name'] as String))),
                      ],
                      onChanged: (v) => _onRegionSelected(v),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () => _onRegionSelected('Lokasi Anda'),
                          icon: const Icon(Icons.my_location, size: 18),
                          label: const Text('Gunakan Lokasi Saya'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF14B8A6),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        onPressed: _toggleCycle,
                        icon: Icon(_isCycling ? Icons.pause : Icons.play_arrow,
                            size: 18),
                        label: Text(_isCycling ? 'Stop' : 'Demo'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: widget.isDark
                              ? const Color(0xFF6EE7B7)
                              : const Color(0xFF10B981),
                          foregroundColor: widget.isDark
                              ? const Color(0xFF1F2937)
                              : Colors.white,
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // ✨ COMPASS CONTAINER
            if (_isLoading)
              Container(
                height: 300,
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? const Color(0xFF1F2937)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: const Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF14B8A6),
                  ),
                ),
              )
            else
              Container(
                padding: const EdgeInsets.all(32),
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? const Color(0xFF1F2937)
                      : Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // ✨ COMPASS DESIGN
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Outer rings
                        ...List.generate(3, (i) {
                          return Container(
                            width: 250 - (i * 30),
                            height: 250 - (i * 30),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: const Color(0xFF14B8A6)
                                    .withOpacity(0.2 - (i * 0.05)),
                                width: 2,
                              ),
                            ),
                          );
                        }),

                        // Main compass circle
                        Container(
                          width: 190,
                          height: 190,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: RadialGradient(
                              colors: widget.isDark
                                  ? [
                                      const Color(0xFF374151),
                                      const Color(0xFF1F2937)
                                    ]
                                  : [
                                      const Color(0xFFCCFBF1),
                                      const Color(0xFF99F6E4)
                                    ],
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF14B8A6)
                                    .withOpacity(0.3),
                                blurRadius: 30,
                                spreadRadius: -5,
                              ),
                            ],
                          ),
                        ),

                        // Inner content
                        Container(
                          width: 160,
                          height: 160,
                          decoration: BoxDecoration(
                            color: widget.isDark
                                ? const Color(0xFF1F2937)
                                : Colors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(0.1),
                                blurRadius: 20,
                                spreadRadius: -5,
                              ),
                            ],
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Compass Arrow
                              ScaleTransition(
                                scale: _pulseAnimation,
                                child: Transform.rotate(
                                  angle: ((_qiblaDirection -
                                              (_deviceHeading ?? 0)) %
                                          360) *
                                      math.pi /
                                      180,
                                  child: Icon(
                                    Icons.navigation,
                                    size: 52,
                                    color: const Color(0xFF14B8A6),
                                    shadows: [
                                      Shadow(
                                        color: const Color(0xFF14B8A6)
                                            .withOpacity(0.5),
                                        blurRadius: 10,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 12),

                              // Degree
                              Text(
                                '${_qiblaDirection.toStringAsFixed(1)}°',
                                style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: widget.isDark
                                      ? Colors.white
                                      : const Color(0xFF1F2937),
                                ),
                              ),
                              const SizedBox(height: 4),

                              // Direction & Distance
                              Text(
                                _getDirectionName(_qiblaDirection),
                                style: TextStyle(
                                  fontSize: 13,
                                  color: widget.isDark
                                      ? Colors.grey[400]
                                      : Colors.grey[600],
                                ),
                              ),
                              if (_selectedRegion != null &&
                                  _selectedRegion!['lat'] != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Text(
                                    '${calculateDistanceToKaabah(_selectedRegion!['lat'], _selectedRegion!['lon']).toStringAsFixed(0)} km',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: const Color(0xFF14B8A6),
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Instructions
                    Text(
                      'Arahkan perangkat ke arah panah untuk menemukan kiblat',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: widget.isDark
                            ? Colors.grey[400]
                            : Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),

                    // Compass Accuracy
                    if (_compassAccuracy != null)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: _compassAccuracy! > 2.5
                              ? Colors.green.withOpacity(0.1)
                              : Colors.orange.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              _compassAccuracy! > 2.5
                                  ? Icons.check_circle
                                  : Icons.warning,
                              size: 16,
                              color: _compassAccuracy! > 2.5
                                  ? Colors.green
                                  : Colors.orange,
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _compassAccuracy! > 2.5
                                  ? 'Kompas: Akurat'
                                  : (_compassAccuracy! > 1.5
                                      ? 'Kompas: Sedang'
                                      : 'Kalibrasi Diperlukan'),
                              style: TextStyle(
                                fontSize: 12,
                                color: _compassAccuracy! > 2.5
                                    ? Colors.green
                                    : Colors.orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),

            const SizedBox(height: 24),

            // ✨ ERROR MESSAGES
            if (_error != null)
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? const Color(0xFFDC2626).withOpacity(0.2)
                      : const Color(0xFFFEE2E2),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.isDark
                        ? const Color(0xFFDC2626)
                        : const Color(0xFFEF4444),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.error_outline,
                      color: widget.isDark
                          ? const Color(0xFFFCA5A5)
                          : const Color(0xFFDC2626),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _error!,
                        style: TextStyle(
                          fontSize: 13,
                          color: widget.isDark
                              ? Colors.grey[300]
                              : const Color(0xFF1F2937),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

            // ✨ INFO CARD
            if (!_hasCompassService)
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? const Color(0xFFF59E0B).withOpacity(0.2)
                      : const Color(0xFFFEF3C7),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.isDark
                        ? const Color(0xFFF59E0B)
                        : const Color(0xFFD97706),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      color: widget.isDark
                          ? const Color(0xFFFCD34D)
                          : const Color(0xFFD97706),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Text(
                        'Kompas tidak tersedia. Arah kiblat ditampilkan tetapi perangkat tidak akan menunjukkan arah yang tepat.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF92400E),
                        ),
                      ),
                    ),
                  ],
                ),
              )
            else
              Container(
                margin: const EdgeInsets.only(top: 16),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: widget.isDark
                      ? const Color(0xFF0F766E).withOpacity(0.2)
                      : const Color(0xFFCCFBF1),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: widget.isDark
                        ? const Color(0xFF14B8A6)
                        : const Color(0xFF0F766E),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.info_outline,
                      color: widget.isDark
                          ? const Color(0xFF5EEAD4)
: const Color(0xFF0F766E),
),
const SizedBox(width: 12),
Expanded(
child: Text(
'Pastikan sensor kompas perangkat Anda aktif untuk hasil yang akurat',
style: TextStyle(
fontSize: 12,
color: widget.isDark
? Colors.grey[300]
: const Color(0xFF1F2937),
),
),
),
],
),
),
],
),
),
);
}
}