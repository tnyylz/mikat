import 'dart:math' as math;

/// Pure Dart geographic distance and text-normalization helpers.
abstract final class GeoUtils {
  /// Threshold above which prayer times and notifications must refresh.
  static const double refreshDistanceThresholdKm = 25.0;

  static const double _earthRadiusKm = 6371.0;

  /// Calculates great-circle distance in kilometers using the Haversine formula.
  static double haversineDistanceKm({
    required double lat1,
    required double lon1,
    required double lat2,
    required double lon2,
  }) {
    final dLat = _toRadians(lat2 - lat1);
    final dLon = _toRadians(lon2 - lon1);
    final radLat1 = _toRadians(lat1);
    final radLat2 = _toRadians(lat2);

    final sinHalfLat = math.sin(dLat / 2);
    final sinHalfLon = math.sin(dLon / 2);

    final a = (sinHalfLat * sinHalfLat) +
        math.cos(radLat1) * math.cos(radLat2) * (sinHalfLon * sinHalfLon);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return _earthRadiusKm * c;
  }

  /// Normalizes a city or country query for Turkish- and accent-insensitive
  /// offline matching.
  static String normalizeForSearch(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty) return '';

    final buffer = StringBuffer();
    for (final rune in trimmed.runes) {
      final char = String.fromCharCode(rune);
      switch (char) {
        case 'İ':
        case 'I':
        case 'ı':
        case 'i':
        case 'î':
        case 'Î':
        case 'í':
        case 'Í':
        case 'ì':
        case 'Ì':
          buffer.write('i');
        case 'Ş':
        case 'ş':
          buffer.write('s');
        case 'Ğ':
        case 'ğ':
          buffer.write('g');
        case 'Ü':
        case 'ü':
        case 'û':
        case 'Û':
        case 'ú':
        case 'Ú':
        case 'ù':
        case 'Ù':
          buffer.write('u');
        case 'Ö':
        case 'ö':
        case 'ô':
        case 'Ô':
        case 'ó':
        case 'Ó':
        case 'ò':
        case 'Ò':
          buffer.write('o');
        case 'Ç':
        case 'ç':
          buffer.write('c');
        case 'â':
        case 'Â':
        case 'á':
        case 'Á':
        case 'à':
        case 'À':
        case 'ä':
        case 'Ä':
          buffer.write('a');
        case 'é':
        case 'É':
        case 'è':
        case 'È':
        case 'ê':
        case 'Ê':
          buffer.write('e');
        default:
          buffer.write(char.toLowerCase());
      }
    }
    return buffer.toString();
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180.0);
}
