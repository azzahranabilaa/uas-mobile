import 'dart:math' as math;

/// Calculate initial bearing (forward azimuth) from point (lat1, lon1)
/// to Ka'bah (21.422487, 39.826206). Returns degrees in range [0,360).
double calculateQiblaDirection(double lat1, double lon1) {
  const double kaabaLat = 21.422487;
  const double kaabaLon = 39.826206;

  final lat1Rad = _degToRad(lat1);
  final lat2Rad = _degToRad(kaabaLat);
  final dLonRad = _degToRad(kaabaLon - lon1);

  final y = math.sin(dLonRad) * math.cos(lat2Rad);
  final x = math.cos(lat1Rad) * math.sin(lat2Rad) -
      math.sin(lat1Rad) * math.cos(lat2Rad) * math.cos(dLonRad);
  final bearingRad = math.atan2(y, x);
  final bearingDeg = (_radToDeg(bearingRad) + 360) % 360;
  return bearingDeg;
}

/// Calculate distance to Ka'bah in kilometers using Haversine formula
double calculateDistanceToKaabah(double lat1, double lon1) {
  const double kaabaLat = 21.422487;
  const double kaabaLon = 39.826206;
  const double earthRadius = 6371.0; // km

  final lat1Rad = _degToRad(lat1);
  final lat2Rad = _degToRad(kaabaLat);
  final dLatRad = _degToRad(kaabaLat - lat1);
  final dLonRad = _degToRad(kaabaLon - lon1);

  final a = math.sin(dLatRad / 2) * math.sin(dLatRad / 2) +
      math.cos(lat1Rad) * math.cos(lat2Rad) *
      math.sin(dLonRad / 2) * math.sin(dLonRad / 2);

  final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
  return earthRadius * c;
}

double _degToRad(double deg) => deg * (math.pi / 180.0);
double _radToDeg(double rad) => rad * (180.0 / math.pi);