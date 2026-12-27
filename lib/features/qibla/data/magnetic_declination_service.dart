import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geomag/geomag.dart';

/// Computes offline magnetic declination (in degrees) using NOAA's World
/// Magnetic Model (`geomag`).
class MagneticDeclinationService {
  MagneticDeclinationService({GeoMag? geoMag}) {
    _geoMag = geoMag;
  }

  GeoMag? _geoMag;

  /// Returns magnetic declination in degrees for ([latitude], [longitude]) on
  /// [date] (east positive, west negative).
  double getDeclinationDegrees({
    required double latitude,
    required double longitude,
    DateTime? date,
  }) {
    final model = _geoMag ??= GeoMag();
    final result = model.calculate(latitude, longitude, 0, date ?? DateTime.now());
    return result.dec;
  }
}

final magneticDeclinationServiceProvider = Provider<MagneticDeclinationService>(
  (ref) => MagneticDeclinationService(),
);
