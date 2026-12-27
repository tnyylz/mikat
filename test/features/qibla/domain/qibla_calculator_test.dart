import 'package:flutter_test/flutter_test.dart';

import 'package:mikat/features/qibla/data/magnetic_declination_service.dart';
import 'package:mikat/features/qibla/domain/qibla_calculator.dart';

void main() {
  group('QiblaCalculator.calculateQiblaBearing', () {
    test('matches known great-circle bearings for reference cities', () {
      final istanbul = QiblaCalculator.calculateQiblaBearing(
        latitude: 41.0082,
        longitude: 28.9784,
      );
      final bursa = QiblaCalculator.calculateQiblaBearing(
        latitude: 40.1885,
        longitude: 29.0610,
      );
      final london = QiblaCalculator.calculateQiblaBearing(
        latitude: 51.5074,
        longitude: -0.1278,
      );
      final oslo = QiblaCalculator.calculateQiblaBearing(
        latitude: 59.9139,
        longitude: 10.7522,
      );
      final makkahExact = QiblaCalculator.calculateQiblaBearing(
        latitude: QiblaCalculator.kaabaLatitude,
        longitude: QiblaCalculator.kaabaLongitude,
      );

      expect(istanbul, closeTo(151.5, 1.0));
      expect(bursa, closeTo(150.2, 1.0));
      expect(london, closeTo(118.9, 1.0));
      expect(oslo, closeTo(138.9, 1.0));
      expect(makkahExact, 0.0);
    });
  });

  group('QiblaCalculator magnetic declination and wrap-around', () {
    test('applies positive and negative declination cleanly across 0/360', () {
      expect(
        QiblaCalculator.applyMagneticDeclination(
          magneticHeadingDegrees: 358.0,
          declinationDegrees: 6.0,
        ),
        closeTo(4.0, 0.001),
      );
      expect(
        QiblaCalculator.applyMagneticDeclination(
          magneticHeadingDegrees: 3.0,
          declinationDegrees: -7.5,
        ),
        closeTo(355.5, 0.001),
      );
    });

    test('detects Qibla alignment across 0/360 boundary', () {
      expect(
        QiblaCalculator.isAlignedWithQibla(
          trueHeadingDegrees: 150.0,
          qiblaBearingDegrees: 151.5,
        ),
        isTrue,
      );
      expect(
        QiblaCalculator.isAlignedWithQibla(
          trueHeadingDegrees: 358.0,
          qiblaBearingDegrees: 2.0,
        ),
        isTrue,
      );
      expect(
        QiblaCalculator.isAlignedWithQibla(
          trueHeadingDegrees: 90.0,
          qiblaBearingDegrees: 151.5,
        ),
        isFalse,
      );
    });
  });

  group('MagneticDeclinationService', () {
    test('computes plausible offline WMM declination for Istanbul and London',
        () {
      final service = MagneticDeclinationService();
      final istanbulDec = service.getDeclinationDegrees(
        latitude: 41.0082,
        longitude: 28.9784,
        date: DateTime.utc(2026, 4, 15),
      );
      final londonDec = service.getDeclinationDegrees(
        latitude: 51.5074,
        longitude: -0.1278,
        date: DateTime.utc(2026, 4, 15),
      );

      // Istanbul is ~+6° East, London is near 0°..+2° East.
      expect(istanbulDec, inInclusiveRange(3.0, 9.0));
      expect(londonDec, inInclusiveRange(-3.0, 4.0));
    });
  });
}
