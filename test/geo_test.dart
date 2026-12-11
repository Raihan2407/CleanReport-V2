import 'package:flutter_test/flutter_test.dart';

import 'package:cleanreport/geo.dart';

void main() {
  group('distanceMeters (haversine)', () {
    test('titik yang sama berjarak 0 meter', () {
      expect(distanceMeters(0.9167, 104.45, 0.9167, 104.45), closeTo(0, 0.001));
    });

    test('1 derajat lintang sekitar 111,2 km', () {
      final d = distanceMeters(0, 104.45, 1, 104.45);
      expect(d, closeTo(111195, 200));
    });

    test('simetris: A ke B sama dengan B ke A', () {
      final ab = distanceMeters(0.9167, 104.45, 0.9200, 104.4600);
      final ba = distanceMeters(0.9200, 104.4600, 0.9167, 104.45);
      expect(ab, closeTo(ba, 0.001));
    });

    test('titik ~100 m masuk radius peringatan ganda (150 m)', () {
      // 0.0009 derajat lintang ~ 100 m
      final d = distanceMeters(0.9167, 104.45, 0.9176, 104.45);
      expect(d, lessThan(150));
      expect(d, greaterThan(50));
    });

    test('titik ~500 m berada di luar radius 150 m', () {
      final d = distanceMeters(0.9167, 104.45, 0.9212, 104.45);
      expect(d, greaterThan(150));
    });
  });
}
