import 'dart:math' as math;

/// Pure Dart Qibla great-circle bearing and compass angle helpers.
abstract final class QiblaCalculator {
  /// Kaaba coordinates defined in `PROJE.md` (Section 2.4).
  static const double kaabaLatitude = 21.4225;
  static const double kaabaLongitude = 39.8262;

  static const double defaultAlignmentToleranceDegrees = 5.0;

  /// Normalizes any angle in degrees into `[0, 360)`.
  static double normalizeDegrees(double degrees) {
    final mod = degrees % 360.0;
    return mod < 0 ? mod + 360.0 : mod;
  }

  /// Calculates the great-circle initial bearing (in degrees clockwise from
  /// true north, `[0, 360)`) from ([latitude], [longitude]) toward the Kaaba.
  static double calculateQiblaBearing({
    required double latitude,
    required double longitude,
  }) {
    final lat1 = _toRadians(latitude);
    final lon1 = _toRadians(longitude);
    final lat2 = _toRadians(kaabaLatitude);
    final lon2 = _toRadians(kaabaLongitude);

    final dLon = lon2 - lon1;
    final y = math.sin(dLon) * math.cos(lat2);
    final x = math.cos(lat1) * math.sin(lat2) -
        math.sin(lat1) * math.cos(lat2) * math.cos(dLon);

    if (y == 0 && x == 0) {
      return 0.0;
    }

    final bearingRadians = math.atan2(y, x);
    return normalizeDegrees(_toDegrees(bearingRadians));
  }

  /// Great-circle distance in kilometers from ([latitude], [longitude]) to the Kaaba.
  static double distanceToKaabaKm({
    required double latitude,
    required double longitude,
  }) {
    const earthRadiusKm = 6371.0;
    final dLat = _toRadians(kaabaLatitude - latitude);
    final dLon = _toRadians(kaabaLongitude - longitude);
    final lat1 = _toRadians(latitude);
    final lat2 = _toRadians(kaabaLatitude);

    final a = math.sin(dLon / 2) *
            math.sin(dLon / 2) *
            math.cos(lat1) *
            math.cos(lat2) +
        math.sin(dLat / 2) * math.sin(dLat / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  /// Converts a magnetic north heading into a true north heading by adding
  /// the local magnetic declination (`east positive, west negative`).
  static double applyMagneticDeclination({
    required double magneticHeadingDegrees,
    required double declinationDegrees,
  }) {
    return normalizeDegrees(magneticHeadingDegrees + declinationDegrees);
  }

  /// Returns the signed shortest angular difference `(target - current)` in
  /// `(-180, +180]`. Positive means clockwise, negative means counter-clockwise.
  static double signedShortestAngleDifference({
    required double targetDegrees,
    required double currentDegrees,
  }) {
    var diff = normalizeDegrees(targetDegrees - currentDegrees);
    if (diff > 180.0) {
      diff -= 360.0;
    }
    return diff;
  }

  /// Returns `true` when [trueHeadingDegrees] is within [toleranceDegrees]
  /// of [qiblaBearingDegrees].
  static bool isAlignedWithQibla({
    required double trueHeadingDegrees,
    required double qiblaBearingDegrees,
    double toleranceDegrees = defaultAlignmentToleranceDegrees,
  }) {
    final diff = signedShortestAngleDifference(
      targetDegrees: qiblaBearingDegrees,
      currentDegrees: trueHeadingDegrees,
    ).abs();
    return diff <= toleranceDegrees;
  }

  static double _toRadians(double degrees) => degrees * (math.pi / 180.0);
  static double _toDegrees(double radians) => radians * (180.0 / math.pi);
}
