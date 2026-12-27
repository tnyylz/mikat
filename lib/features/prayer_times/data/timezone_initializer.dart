import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Idempotent initializer and lookup helper for the IANA timezone database.
abstract final class TimezoneInitializer {
  static bool _initialized = false;

  static void ensureInitialized() {
    if (_initialized) return;
    tz_data.initializeTimeZones();
    _initialized = true;
  }

  /// Resolves an IANA [timeZoneId] to a [tz.Location], falling back safely
  /// to [tz.UTC] if an unknown identifier is supplied.
  static tz.Location resolveLocation(String timeZoneId) {
    ensureInitialized();
    try {
      return tz.getLocation(timeZoneId);
    } on tz.LocationNotFoundException {
      return tz.UTC;
    }
  }
}
