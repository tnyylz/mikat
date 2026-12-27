import 'dart:convert';

import 'city_entry.dart';
import 'geo_utils.dart';

typedef _IndexedCity = ({
  CityEntry city,
  String normalizedName,
  String normalizedCountry,
  String normalizedCode,
});

/// Pure Dart offline city catalog with nearest-city lookup and fast search.
class CityCatalog {
  CityCatalog(List<CityEntry> cities)
      : _indexed = cities
            .map(
              (city) => (
                city: city,
                normalizedName: GeoUtils.normalizeForSearch(city.name),
                normalizedCountry: GeoUtils.normalizeForSearch(city.country),
                normalizedCode: city.countryCode.trim().toLowerCase(),
              ),
            )
            .toList(growable: false);

  factory CityCatalog.fromJsonString(String jsonString) {
    final decoded = jsonDecode(jsonString) as List<dynamic>;
    final cities = decoded
        .map((item) => CityEntry.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
    return CityCatalog(cities);
  }

  /// Common Turkish geographic exonyms mapped to normalized GeoNames names.
  static const Map<String, String> _turkishSearchAliases = <String, String>{
    'mekke': 'makkah',
    'medine': 'medina',
    'londra': 'london',
    'kahire': 'cairo',
    'kudus': 'jerusalem',
    'sam': 'damascus',
    'bagdat': 'baghdad',
    'viyana': 'vienna',
    'roma': 'rome',
    'atina': 'athens',
    'bruksel': 'brussels',
    'moskova': 'moscow',
    'pekın': 'beijing',
    'pekin': 'beijing',
    'munih': 'munich',
    'koln': 'cologne',
    'zurih': 'zurich',
    'cenevre': 'geneva',
    'prag': 'prague',
    'varsova': 'warsaw',
    'budapeste': 'budapest',
    'bukres': 'bucharest',
    'belgrad': 'belgrade',
    'saraybosna': 'sarajevo',
    'uskup': 'skopje',
    'selanik': 'thessaloniki',
    'lefkosa': 'nicosia',
  };

  final List<_IndexedCity> _indexed;

  int get length => _indexed.length;

  List<CityEntry> get cities =>
      _indexed.map((entry) => entry.city).toList(growable: false);

  /// Finds the closest city to the supplied coordinates using Haversine distance.
  CityEntry? findNearestCity({
    required double latitude,
    required double longitude,
  }) {
    if (_indexed.isEmpty) return null;

    var bestCity = _indexed.first.city;
    var bestDistance = GeoUtils.haversineDistanceKm(
      lat1: latitude,
      lon1: longitude,
      lat2: bestCity.latitude,
      lon2: bestCity.longitude,
    );

    for (var i = 1; i < _indexed.length; i++) {
      final candidate = _indexed[i].city;
      final distance = GeoUtils.haversineDistanceKm(
        lat1: latitude,
        lon1: longitude,
        lat2: candidate.latitude,
        lon2: candidate.longitude,
      );
      if (distance < bestDistance) {
        bestDistance = distance;
        bestCity = candidate;
      }
    }

    return bestCity;
  }

  /// Searches cities offline, ranking exact/prefix name matches before substring
  /// and country matches.
  List<CityEntry> searchCities(String query, {int limit = 30}) {
    if (_indexed.isEmpty || limit <= 0) return const <CityEntry>[];

    final normalizedQuery = GeoUtils.normalizeForSearch(query);
    if (normalizedQuery.isEmpty) {
      return _indexed
          .take(limit)
          .map((entry) => entry.city)
          .toList(growable: false);
    }

    final aliasTarget = _turkishSearchAliases[normalizedQuery];

    final prefixMatches = <CityEntry>[];
    final nameContainsMatches = <CityEntry>[];
    final countryMatches = <CityEntry>[];

    for (final entry in _indexed) {
      final matchesPrimaryPrefix =
          entry.normalizedName.startsWith(normalizedQuery);
      final matchesAliasPrefix =
          aliasTarget != null && entry.normalizedName.startsWith(aliasTarget);

      if (matchesPrimaryPrefix || matchesAliasPrefix) {
        prefixMatches.add(entry.city);
      } else if (entry.normalizedName.contains(normalizedQuery) ||
          (aliasTarget != null && entry.normalizedName.contains(aliasTarget))) {
        nameContainsMatches.add(entry.city);
      } else if (entry.normalizedCountry.contains(normalizedQuery) ||
          entry.normalizedCode == normalizedQuery) {
        countryMatches.add(entry.city);
      }
    }

    final combined = <CityEntry>[];
    for (final list in [prefixMatches, nameContainsMatches, countryMatches]) {
      for (final city in list) {
        combined.add(city);
        if (combined.length >= limit) {
          return combined;
        }
      }
    }
    return combined;
  }
}
