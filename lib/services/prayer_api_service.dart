import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/prayer_time_model.dart';

class PrayerApiService {
  static const String baseUrl = 'https://api.aladhan.com/v1';

  static Future<PrayerTimeModel> getPrayerTimes(double latitude, double longitude) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/timings?latitude=$latitude&longitude=$longitude&method=2'),
      );

      if (response.statusCode == 200) {
        return PrayerTimeModel.fromJson(json.decode(response.body));
      } else {
        throw Exception('Failed to load prayer times');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }

  static Future<Map<String, dynamic>> getQiblaDirection(double latitude, double longitude) async {
    try {
      final response = await http.get(
        Uri.parse('$baseUrl/qibla/$latitude/$longitude'),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return {
          'direction': data['data']['direction'],
          'latitude': data['data']['latitude'],
          'longitude': data['data']['longitude'],
        };
      } else {
        throw Exception('Failed to load qibla direction');
      }
    } catch (e) {
      throw Exception('Error: $e');
    }
  }
}
