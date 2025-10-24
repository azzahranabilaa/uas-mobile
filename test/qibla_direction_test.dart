import 'package:flutter_test/flutter_test.dart';
import 'package:mysoul/utils/qibla.dart';

void main() {
  test('calculateQiblaDirection returns expected range', () {
    final malang = calculateQiblaDirection(-7.983908, 112.621391);
    final jakarta = calculateQiblaDirection(-6.208763, 106.845599);

    expect(malang, isNonNegative);
    expect(malang, lessThan(360));

    expect(jakarta, isNonNegative);
    expect(jakarta, lessThan(360));

    // Ensure deterministic values
    expect(calculateQiblaDirection(-7.983908, 112.621391), closeTo(malang, 0.0001));
  });
}
