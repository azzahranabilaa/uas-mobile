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

class _KiblatScreenState extends State<KiblatScreen> {
  double _qiblaDirection = 294.0;
  bool _isLoading = true;
  String _location = 'Mengambil lokasi...';
  String? _error;
  Map<String, dynamic>? _selectedRegion;
  double? _deviceHeading;
  StreamSubscription<CompassEvent>? _compassSub;
  // smoothing factor for heading (alpha in exp smoothing)
  final double _headingSmoothing = 0.15;
  // Compass service status
  bool _hasCompassService = true;
  // Cycle control
  Timer? _cycleTimer;
  bool _isCycling = false;
  int _cycleIndex = 0;
  // whether the user manually selected a region (persisted preference)
  bool _userSelected = false;
  // Compass accuracy estimate (0-3), null if unknown
  double? _compassAccuracy;

  // Predefined regions (name, lat, lon)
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
    _listenToCompass();
    // restore saved region first; if none chosen, then load device location
    _restoreSelectedRegion().then((_) {
      if (!_userSelected) {
        _loadQiblaDirection();
      }
    });
  }

  Future<void> _restoreSelectedRegion() async {
    final prefs = await SharedPreferences.getInstance();
    final name = prefs.getString('selected_region_name');
    if (name != null) {
      // if name is 'Lokasi Anda', try to load location, else pick region
      if (name == 'Lokasi Anda') {
        await _loadQiblaDirection();
      } else {
        final found = _regions.firstWhere((r) => r['name'] == name, orElse: () => _regions.first);
        setState(() {
          _selectedRegion = found;
          _qiblaDirection = calculateQiblaDirection(found['lat'], found['lon']);
          _location = found['name'];
          _userSelected = true;
        });
      }
    }
  }

  Future<void> _listenToCompass() async {
    try {
      final hasService = await FlutterCompass.events?.isEmpty.then((empty) => !empty) ?? false;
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
            // apply simple exponential smoothing
            final smoothed = _deviceHeading == null
                ? raw
                : (_headingSmoothing * raw) + ((1 - _headingSmoothing) * _deviceHeading!);
            setState(() {
              _deviceHeading = smoothed;
              // some FlutterCompass implementations provide accuracy in 'accuracy' property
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
          _error = 'Izin lokasi ditolak permanen. Aktifkan di pengaturan perangkat';
          _isLoading = false;
        });
        return;
      }

      if (permission == LocationPermission.whileInUse || permission == LocationPermission.always) {
        Position position = await Geolocator.getCurrentPosition();
        // Use local calculation for bearing to Ka'bah (via util)
        final dir = calculateQiblaDirection(position.latitude, position.longitude);
        setState(() {
          _qiblaDirection = dir;
          _selectedRegion = {'name': 'Lokasi Anda', 'lat': position.latitude, 'lon': position.longitude};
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

  // Internal helper functions removed in favor of shared util in lib/utils/qibla.dart

  Future<void> _onRegionSelected(String? name) async {
    if (name == null) return;
    if (name == 'Lokasi Anda') {
      setState(() {
        _isLoading = true;
        _location = 'Mengambil lokasi...';
      });
      await _loadQiblaDirection();
      // treat using device location as a user selection
      if (!mounted) return;
      setState(() {
        _userSelected = true;
      });
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('selected_region_name', 'Lokasi Anda');
      return;
    }

    final found = _regions.firstWhere((r) => r['name'] == name, orElse: () => _regions.first);
    final dir = calculateQiblaDirection(found['lat'], found['lon']);
    
    if (!mounted) return;
    setState(() {
      _selectedRegion = found;
      _qiblaDirection = dir;
      _location = found['name'];
      // reset cycling index to selected
      _cycleIndex = _regions.indexOf(found);
      _userSelected = true;
    });

    // If user manually selects a region, stop auto-cycling (if running)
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

    // start cycling every 2.5 seconds
    setState(() {
      _isCycling = true;
      _cycleIndex = 0;
      // starting auto-cycle clears previous manual selection state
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
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          // Header
          Container(
            decoration: BoxDecoration(
              color: widget.isDark ? const Color(0xFF115E59) : const Color(0xFFCCFBF1),
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Icon(
                  Icons.explore_rounded,
                  color: widget.isDark ? const Color(0xFF99F6E4) : const Color(0xFF0F766E),
                  size: 32,
                ),
                const SizedBox(height: 8),
                Text(
                  'Arah Kiblat',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.location_on,
                      size: 14,
                      color: widget.isDark ? const Color(0xFF99F6E4) : const Color(0xFF0F766E),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _location,
                      style: TextStyle(
                        fontSize: 13,
                        color: widget.isDark ? const Color(0xFF99F6E4) : const Color(0xFF0F766E),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Region selector
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: Material(
                    color: Colors.transparent,
                    child: InputDecorator(
                      decoration: InputDecoration(
                        filled: true,
                        fillColor: widget.isDark ? const Color(0xFF111827) : Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                      ),
                      child: DropdownButton<String>(
                        isExpanded: true,
                        value: _selectedRegion != null ? _selectedRegion!['name'] as String : null,
                        underline: const SizedBox.shrink(),
                        hint: const Text('Pilih wilayah / lokasi'),
                        items: [
                          const DropdownMenuItem(value: 'Lokasi Anda', child: Text('Lokasi Anda')),
                          ..._regions.map((r) => DropdownMenuItem(value: r['name'] as String, child: Text(r['name'] as String))),
                        ],
                        onChanged: (v) => _onRegionSelected(v),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    ElevatedButton(
                      onPressed: () => _onRegionSelected('Lokasi Anda'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: widget.isDark ? const Color(0xFF0F766E) : const Color(0xFF0F766E),
                      ),
                      child: const Text('Gunakan Lokasi'),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _toggleCycle,
                          icon: Icon(_isCycling ? Icons.pause : Icons.play_arrow, size: 16),
                          label: Text(_isCycling ? 'Stop' : 'Cycle All'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: widget.isDark ? const Color(0xFF6EE7B7) : const Color(0xFF10B981),
                            minimumSize: const Size(110, 36),
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton(
                          onPressed: () {
                            // show all regions modal
                            showDialog(
                              context: context,
                              builder: (_) => StatefulBuilder(
                                builder: (ctx, setStateDialog) {
                                  String query = '';
                                  List<Map<String, dynamic>> filtered = _regions;
                                  return AlertDialog(
                                    title: const Text('All Regions'),
                                    content: SizedBox(
                                      width: double.maxFinite,
                                      child: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          TextField(
                                            decoration: const InputDecoration(hintText: 'Search regions'),
                                            onChanged: (v) {
                                              setStateDialog(() {
                                                query = v.toLowerCase();
                                                filtered = _regions.where((r) => (r['name'] as String).toLowerCase().contains(query)).toList();
                                              });
                                            },
                                          ),
                                          const SizedBox(height: 8),
                                          Expanded(
                                            child: ListView.builder(
                                              shrinkWrap: true,
                                              itemCount: filtered.length,
                                              itemBuilder: (c, i) {
                                                final r = filtered[i];
                                                final dir = calculateQiblaDirection(r['lat'], r['lon']);
                                                return ListTile(
                                                  title: Text(r['name']),
                                                  subtitle: Text('${dir.toStringAsFixed(1)}°'),
                                                  onTap: () async {
                                                    final nav = Navigator.of(context);
                                                    nav.pop();
                                                    await _onRegionSelected(r['name']);
                                                  },
                                                );
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            );
                          },
                          child: const Text('All Regions'),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),


          // Compass
          if (_isLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(40),
                child: CircularProgressIndicator(),
              ),
            )
          else
            Container(
              decoration: BoxDecoration(
                color: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha((0.1 * 255).round()),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              padding: const EdgeInsets.all(32),
              child: Column(
                children: [
                  Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: LinearGradient(
                        colors: widget.isDark
                            ? [const Color(0xFF374151), const Color.fromARGB(255, 249, 249, 249)]
                            : [const Color(0xFFCCFBF1), const Color(0xFF99F6E4)],
                      ),
                    ),
                    child: Center(
                      child: Container(
                        width: 180,
                        height: 180,
                        decoration: BoxDecoration(
                          color: widget.isDark ? const Color(0xFF1F2937) : Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha((0.1 * 255).round()),
                              blurRadius: 20,
                              spreadRadius: -5,
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Rotate arrow relative to device heading: arrowAngle = qibla - heading
                            Transform.rotate(
                              angle: ((_qiblaDirection - (_deviceHeading ?? 0)) % 360) * math.pi / 180,
                              child: Icon(
                                Icons.navigation,
                                size: 48,
                                color: widget.isDark ? const Color(0xFF14B8A6) : const Color.fromARGB(255, 10, 82, 76),
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              '${_qiblaDirection.toStringAsFixed(1)}°',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: widget.isDark ? Colors.white : const Color(0xFF1F2937),
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getDirectionName(_qiblaDirection),
                              style: TextStyle(
                                fontSize: 13,
                                color: widget.isDark ? const Color.fromARGB(255, 94, 91, 91) : const Color.fromARGB(255, 219, 213, 213),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Arahkan perangkat ke arah panah untuk menemukan kiblat',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 8),
                  if (_compassAccuracy != null)
                    Text(
                      _compassAccuracy! > 2.5
                          ? 'Kompas: akurat'
                          : (_compassAccuracy! > 1.5 ? 'Kompas: sedang' : 'Kompas: lemah, kalibrasi diperlukan'),
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.isDark ? Colors.grey[400] : Colors.grey[600],
                      ),
                    ),
                ],
              ),
            ),
          
          const SizedBox(height: 24),

          if (_error != null)
            Container(
              decoration: BoxDecoration(
                color: widget.isDark 
                    ? const Color(0xFFDC2626).withAlpha((0.2 * 255).round()) 
                    : const Color(0xFFFEE2E2),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.isDark ? const Color(0xFFDC2626) : const Color(0xFFEF4444),
                ),
              ),
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.only(bottom: 16),
              child: Row(
                children: [
                  Icon(
                    Icons.error_outline,
                    color: widget.isDark ? const Color(0xFFFCA5A5) : const Color(0xFFDC2626),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _error!,
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.isDark ? Colors.grey[300] : const Color(0xFF1F2937),
                      ),
                    ),
                  ),
                ],
              ),
            ),

          // Info Card
          if (!_hasCompassService)
            Container(
              decoration: BoxDecoration(
                color: widget.isDark 
                    ? const Color(0xFFF59E0B).withAlpha((0.2 * 255).round()) 
                    : const Color(0xFFFEF3C7),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.isDark ? const Color(0xFFF59E0B) : const Color(0xFFD97706),
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.warning_amber_rounded,
                    color: widget.isDark ? const Color(0xFFFCD34D) : const Color(0xFFD97706),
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
              decoration: BoxDecoration(
                color: widget.isDark 
                    ? const Color(0xFF0F766E).withAlpha((0.2 * 255).round()) 
                    : const Color(0xFFCCFBF1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: widget.isDark ? const Color(0xFF14B8A6) : const Color(0xFF0F766E),
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: widget.isDark ? const Color(0xFF5EEAD4) : const Color(0xFF0F766E),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Pastikan sensor kompas perangkat Anda aktif untuk hasil yang akurat',
                      style: TextStyle(
                        fontSize: 12,
                        color: widget.isDark ? Colors.grey[300] : const Color(0xFF1F2937),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _compassSub?.cancel();
    super.dispose();
  }
}

// Remember to cancel subscription when widget is disposed
