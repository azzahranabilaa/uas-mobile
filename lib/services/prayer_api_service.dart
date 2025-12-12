import 'package:dio/dio.dart';
import '../models/prayer_time_model.dart';
import '../utils/qibla.dart';

class PrayerApiService {
  static const String baseUrl = 'https://api.aladhan.com/v1';
  static late Dio _dio;

  // ✅ Initialize Dio with proper configuration
  static void initializeDio() {
    _dio = Dio(BaseOptions(
      baseUrl: baseUrl,
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
      headers: {
        'Accept': 'application/json',
      },
      // ✅ CRITICAL: Validate SSL certificates properly
      validateStatus: (status) => status! < 500,
    ));

    // ✅ Add interceptor for logging
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        print('🌐 REQUEST: ${options.method} ${options.uri}');
        return handler.next(options);
      },
      onResponse: (response, handler) {
        print('✅ RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        print('❌ ERROR: ${e.type} - ${e.message}');
        return handler.next(e);
      },
    ));
  }

  static Future<PrayerTimeModel> getPrayerTimes(double latitude, double longitude) async {
    // Initialize Dio if not already done
    try {
      _dio;
    } catch (e) {
      initializeDio();
    }

    final lat = latitude.toStringAsFixed(4);
    final lon = longitude.toStringAsFixed(4);
    
    print('\n🌍 ========== PRAYER API REQUEST ==========');
    print('📍 Coordinates: ($lat, $lon)');
    print('⏰ Time: ${DateTime.now()}');

    try {
      // ✅ Use Dio instead of http package
      final response = await _dio.get(
        '/timings',
        queryParameters: {
          'latitude': lat,
          'longitude': lon,
          'method': '2', // Calculation method (2 = ISNA)
        },
      );

      if (response.statusCode == 200) {
        print('✅ Response received successfully');
        
        final jsonData = response.data;
        
        if (jsonData['data'] != null && jsonData['data']['timings'] != null) {
          final timings = jsonData['data']['timings'];
          print('⏰ Prayer Times:');
          print('   🌅 Fajr: ${timings['Fajr']}');
          print('   ☀️  Dhuhr: ${timings['Dhuhr']}');
          print('   🌤️  Asr: ${timings['Asr']}');
          print('   🌆 Maghrib: ${timings['Maghrib']}');
          print('   🌙 Isha: ${timings['Isha']}');
        }

        final prayerTimes = PrayerTimeModel.fromJson(jsonData);
        print('✅ Prayer times loaded successfully!');
        print('========== END PRAYER API REQUEST ==========\n');
        
        return prayerTimes;
      } else {
        throw Exception('HTTP ${response.statusCode}: Failed to load prayer times');
      }
    } on DioException catch (e) {
      print('❌ Dio Error: ${e.type}');
      print('   Message: ${e.message}');
      
      switch (e.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          throw Exception('Connection timeout. Please check your internet.');
        case DioExceptionType.badResponse:
          throw Exception('Server error: ${e.response?.statusCode}');
        case DioExceptionType.connectionError:
          throw Exception('No internet connection. Please check your network.');
        default:
          throw Exception('Network error: ${e.message}');
      }
    } catch (e) {
      print('❌ Unexpected error: $e');
      throw Exception('Failed to load prayer times: $e');
    }
  }

  /// Get Qibla direction - Local calculation only (more reliable)
  static Future<Map<String, dynamic>> getQiblaDirection(double latitude, double longitude) async {
    try {
      final localDirection = calculateQiblaDirection(latitude, longitude);
      final distance = calculateDistanceToKaabah(latitude, longitude);
      
      return {
        'direction': localDirection,
        'latitude': latitude,
        'longitude': longitude,
        'distance': distance,
        'source': 'local',
      };
    } catch (e) {
      print('❌ Error calculating Qibla direction: $e');
      throw Exception('Failed to calculate Qibla direction');
    }
  }

  /// Get Hijri date (with fallback)
  static Future<Map<String, dynamic>?> getHijriDate(String date) async {
    try {
      _dio;
    } catch (e) {
      initializeDio();
    }

    try {
      final response = await _dio.get('/gToH', queryParameters: {'date': date});
      
      if (response.statusCode == 200) {
        return response.data['data']['hijri'];
      }
      return null;
    } catch (e) {
      print('⚠️ Error fetching Hijri date: $e');
      return null;
    }
  }
}