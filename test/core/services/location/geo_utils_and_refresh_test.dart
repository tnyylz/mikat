import 'package:flutter_test/flutter_test.dart';

import 'package:mikat/core/services/location/geo_utils.dart';
import 'package:mikat/core/services/location/user_location.dart';

void main() {
  group('GeoUtils.haversineDistanceKm', () {
    test('returns 0 for identical coordinates', () {
      final distance = GeoUtils.haversineDistanceKm(
        lat1: 41.0082,
        lon1: 28.9784,
        lat2: 41.0082,
        lon2: 28.9784,
      );
      expect(distance, closeTo(0.0, 0.001));
    });

    test('computes realistic distance between Istanbul and Bursa', () {
      final distance = GeoUtils.haversineDistanceKm(
        lat1: 41.01384,
        lon1: 28.94966,
        lat2: 40.19559,
        lon2: 29.06013,
      );
      expect(distance, inInclusiveRange(88.0, 96.0));
    });
  });

  group('GeoUtils.normalizeForSearch', () {
    test('folds Turkish characters and accents properly', () {
      expect(GeoUtils.normalizeForSearch('İstanbul'), 'istanbul');
      expect(GeoUtils.normalizeForSearch('Iğdır'), 'igdir');
      expect(GeoUtils.normalizeForSearch('Çanakkale'), 'canakkale');
      expect(GeoUtils.normalizeForSearch('Muğla'), 'mugla');
      expect(GeoUtils.normalizeForSearch('Şanlıurfa'), 'sanliurfa');
      expect(GeoUtils.normalizeForSearch('  Ödemiş  '), 'odemis');
    });
  });

  group('shouldRefreshForLocationChange', () {
    const baseIstanbul = UserLocation(
      cityName: 'Istanbul',
      country: 'Turkey',
      countryCode: 'TR',
      latitude: 41.01384,
      longitude: 28.94966,
      timeZoneId: 'Europe/Istanbul',
      source: LocationSource.gps,
    );

    test('returns true when previous location is null', () {
      expect(
        shouldRefreshForLocationChange(
          previous: null,
          newLatitude: 41.01384,
          newLongitude: 28.94966,
          newTimeZoneId: 'Europe/Istanbul',
        ),
        isTrue,
      );
    });

    test('returns false when movement is <= 25 km in same timezone', () {
      // ~0.215° north is roughly 23.9 km.
      expect(
        shouldRefreshForLocationChange(
          previous: baseIstanbul,
          newLatitude: 41.01384 + 0.215,
          newLongitude: 28.94966,
          newTimeZoneId: 'Europe/Istanbul',
        ),
        isFalse,
      );
    });

    test('returns true when movement is > 25 km in same timezone', () {
      // ~0.24° north is roughly 26.7 km.
      expect(
        shouldRefreshForLocationChange(
          previous: baseIstanbul,
          newLatitude: 41.01384 + 0.24,
          newLongitude: 28.94966,
          newTimeZoneId: 'Europe/Istanbul',
        ),
        isTrue,
      );
    });

    test('returns true when timezone changed even at 0 km distance', () {
      expect(
        shouldRefreshForLocationChange(
          previous: baseIstanbul,
          newLatitude: baseIstanbul.latitude,
          newLongitude: baseIstanbul.longitude,
          newTimeZoneId: 'Europe/London',
        ),
        isTrue,
      );
    });
  });
}
