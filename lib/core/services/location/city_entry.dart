/// Represents a city entry from the bundled offline GeoNames catalog.
class CityEntry {
  const CityEntry({
    required this.name,
    required this.country,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.timeZoneId,
  });

  factory CityEntry.fromJson(Map<String, dynamic> json) {
    return CityEntry(
      name: json['name'] as String,
      country: json['country'] as String,
      countryCode: json['countryCode'] as String,
      latitude: (json['latitude'] as num).toDouble(),
      longitude: (json['longitude'] as num).toDouble(),
      timeZoneId: json['timeZoneId'] as String,
    );
  }

  final String name;
  final String country;
  final String countryCode;
  final double latitude;
  final double longitude;
  final String timeZoneId;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'name': name,
        'country': country,
        'countryCode': countryCode,
        'latitude': latitude,
        'longitude': longitude,
        'timeZoneId': timeZoneId,
      };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is CityEntry &&
            other.name == name &&
            other.country == country &&
            other.countryCode == countryCode &&
            other.latitude == latitude &&
            other.longitude == longitude &&
            other.timeZoneId == timeZoneId);
  }

  @override
  int get hashCode => Object.hash(
        name,
        country,
        countryCode,
        latitude,
        longitude,
        timeZoneId,
      );
}
