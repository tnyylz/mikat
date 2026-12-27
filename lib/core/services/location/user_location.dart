import 'dart:convert';

import 'city_entry.dart';
import 'geo_utils.dart';

/// Origin of the active user location.
enum LocationSource {
  gps,
  manual;

  static LocationSource fromStorage(String? raw) {
    return raw == LocationSource.gps.name
        ? LocationSource.gps
        : LocationSource.manual;
  }
}

/// Active resolved location used for prayer times and Qibla calculations.
class UserLocation {
  const UserLocation({
    required this.cityName,
    required this.country,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.timeZoneId,
    required this.source,
  });

  factory UserLocation.fromCity(
    CityEntry city, {
    LocationSource source = LocationSource.manual,
  }) {
    return UserLocation(
      cityName: city.name,
      country: city.country,
      countryCode: city.countryCode,
      latitude: city.latitude,
      longitude: city.longitude,
      timeZoneId: city.timeZoneId,
      source: source,
    );
  }

  factory UserLocation.fromJson(Map<String, dynamic> json) {
    return UserLocation(
      cityName: json['cityName'] as String,
      country: json['country'] as String,
      countryCode: json['countryCode'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timeZoneId: json['timeZoneId'] as String,
      source: LocationSource.fromStorage(json['source'] as String?),
    );
  }

  static UserLocation? tryParseJsonString(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      return UserLocation.fromJson(decoded);
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }

  final String cityName;
  final String country;
  final String countryCode;
  final double latitude;
  final double longitude;
  final String timeZoneId;
  final LocationSource source;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'cityName': cityName,
        'country': country,
        'countryCode': countryCode,
        'latitude': latitude,
        'longitude': longitude,
        'timeZoneId': timeZoneId,
        'source': source.name,
      };

  String toJsonString() => jsonEncode(toJson());

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is UserLocation &&
            other.cityName == cityName &&
            other.country == country &&
            other.countryCode == countryCode &&
            other.latitude == latitude &&
            other.longitude == longitude &&
            other.timeZoneId == timeZoneId &&
            other.source == source);
  }

  @override
  int get hashCode => Object.hash(
        cityName,
        country,
        countryCode,
        latitude,
        longitude,
        timeZoneId,
        source,
      );
}

/// Evaluates `PROJE.md` (Section 2.1): recalculate prayer times and
/// notifications when the user moves more than 25 km OR the timezone changes.
bool shouldRefreshForLocationChange({
  required UserLocation? previous,
  required double newLatitude,
  required double newLongitude,
  required String newTimeZoneId,
}) {
  if (previous == null) return true;
  if (previous.timeZoneId != newTimeZoneId) return true;

  final distanceKm = GeoUtils.haversineDistanceKm(
    lat1: previous.latitude,
    lon1: previous.longitude,
    lat2: newLatitude,
    lon2: newLongitude,
  );
  return distanceKm > GeoUtils.refreshDistanceThresholdKm;
}
