import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:mikat/core/services/location/city_catalog.dart';
import 'package:mikat/features/prayer_times/data/timezone_initializer.dart';

void main() {
  late CityCatalog catalog;

  setUpAll(() {
    TimezoneInitializer.ensureInitialized();
    final jsonString = File('assets/data/cities.json').readAsStringSync();
    catalog = CityCatalog.fromJsonString(jsonString);
  });

  test('bundled GeoNames catalog is non-empty with valid IANA timezones', () {
    expect(catalog.length, greaterThan(5000));

    for (final city in catalog.cities) {
      expect(city.name.trim(), isNotEmpty);
      expect(city.countryCode.trim(), isNotEmpty);
      expect(
        () => tz.getLocation(city.timeZoneId),
        returnsNormally,
        reason: 'Invalid timezone ${city.timeZoneId} for ${city.name}',
      );
    }
  });

  test('findNearestCity resolves all 5 reference coordinates accurately', () {
    final checks = <({
      double lat,
      double lon,
      String expectedName,
      String expectedCountryCode,
    })>[
      (lat: 41.01384, lon: 28.94966, expectedName: 'Istanbul', expectedCountryCode: 'TR'),
      (lat: 40.1885, lon: 29.0610, expectedName: 'Bursa', expectedCountryCode: 'TR'),
      (lat: 21.4225, lon: 39.8262, expectedName: 'Makkah', expectedCountryCode: 'SA'),
      (lat: 51.5074, lon: -0.1278, expectedName: 'London', expectedCountryCode: 'GB'),
      (lat: 59.9139, lon: 10.7522, expectedName: 'Oslo', expectedCountryCode: 'NO'),
    ];

    for (final check in checks) {
      final nearest = catalog.findNearestCity(
        latitude: check.lat,
        longitude: check.lon,
      );
      expect(nearest, isNotNull);
      expect(nearest!.name, check.expectedName);
      expect(nearest.countryCode, check.expectedCountryCode);
    }

    // Central Istanbul (Sultanahmet) resolves to an adjacent Turkish district.
    final sultanahmet = catalog.findNearestCity(
      latitude: 41.0082,
      longitude: 28.9784,
    );
    expect(sultanahmet, isNotNull);
    expect(sultanahmet!.countryCode, 'TR');
    expect(sultanahmet.timeZoneId, 'Europe/Istanbul');
  });

  test('searchCities handles Turkish casing and exonym aliases', () {
    expect(catalog.searchCities('İstanbul').first.name, 'Istanbul');
    expect(catalog.searchCities('istanbul').first.name, 'Istanbul');
    expect(catalog.searchCities('Bursa').first.name, 'Bursa');
    expect(catalog.searchCities('Mekke').first.name, 'Makkah');
    expect(catalog.searchCities('Londra').first.name, 'London');
    expect(catalog.searchCities('Oslo').first.name, 'Oslo');
  });
}
