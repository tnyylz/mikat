import 'package:mikat/core/services/location/user_location.dart';

/// Preset mosque search filters passed to the device's maps app.
enum MosqueSearchPreset {
  mosque,
  masjid,
  fridayMosque;

  String queryForLocale(String localeCode) {
    final isTr = localeCode == 'tr';
    switch (this) {
      case MosqueSearchPreset.mosque:
        return isTr ? 'cami' : 'mosque';
      case MosqueSearchPreset.masjid:
        return isTr ? 'mescit' : 'masjid';
      case MosqueSearchPreset.fridayMosque:
        return isTr ? 'cuma camisi' : 'friday mosque';
    }
  }
}

/// Pure Dart builder for external maps search URIs (zero SDK or API key).
abstract final class MosqueSearchUriBuilder {
  static Uri buildMapUri({
    required UserLocation? location,
    required String query,
    bool preferGeoUri = true,
  }) {
    final cleanQuery = query.trim().isEmpty ? 'mosque' : query.trim();
    if (preferGeoUri && location != null) {
      final lat = location.latitude.toStringAsFixed(6);
      final lng = location.longitude.toStringAsFixed(6);
      return Uri.parse(
        'geo:$lat,$lng?q=${Uri.encodeQueryComponent(cleanQuery)}',
      );
    }

    if (location != null) {
      final lat = location.latitude.toStringAsFixed(5);
      final lng = location.longitude.toStringAsFixed(5);
      return Uri.https(
        'www.openstreetmap.org',
        '/search',
        <String, String>{'query': '$cleanQuery ${location.cityName}'},
      ).replace(fragment: 'map=15/$lat/$lng');
    }

    return Uri.https(
      'www.openstreetmap.org',
      '/search',
      <String, String>{'query': cleanQuery},
    );
  }
}
