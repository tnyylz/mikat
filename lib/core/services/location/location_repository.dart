import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:timezone/timezone.dart' as tz;

import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/prayer_times/data/timezone_initializer.dart';

import 'city_catalog.dart';
import 'city_entry.dart';
import 'device_location_service.dart';
import 'user_location.dart';

typedef CityCatalogLoader = Future<CityCatalog> Function();

/// Coordinates offline city catalog loading, persisted active location,
/// foreground coarse location resolution, and the 25 km / timezone refresh rule.
class LocationRepository {
  LocationRepository({
    required this._storage,
    required this._deviceLocationService,
    CityCatalogLoader? catalogLoader,
  }) : _catalogLoader = catalogLoader ?? _loadBundledCatalog;

  static const String activeLocationKey = 'location.active';
  static const String rationaleShownKey = 'location.rationale_shown';
  static const String citiesAssetPath = 'assets/data/cities.json';

  final PreferencesStorage _storage;
  final DeviceLocationService _deviceLocationService;
  final CityCatalogLoader _catalogLoader;
  CityCatalog? _cachedCatalog;

  static Future<CityCatalog> _loadBundledCatalog() async {
    final jsonString = await rootBundle.loadString(citiesAssetPath);
    return CityCatalog.fromJsonString(jsonString);
  }

  Future<CityCatalog> loadCatalog() async {
    return _cachedCatalog ??= await _catalogLoader();
  }

  UserLocation? loadSavedLocation() {
    return UserLocation.tryParseJsonString(
      _storage.getString(activeLocationKey),
    );
  }

  Future<void> saveLocation(UserLocation location) async {
    await _storage.setString(activeLocationKey, location.toJsonString());
  }

  bool isRationaleShown() {
    return _storage.getString(rationaleShownKey) == 'true';
  }

  Future<void> markRationaleShown() async {
    await _storage.setString(rationaleShownKey, 'true');
  }

  /// Refreshes active GPS location on app open without ever prompting for
  /// permission. Only saves a new location if the device moved > 25 km or its
  /// timezone changed.
  Future<({UserLocation? location, bool didRefresh})> refreshOnAppOpen() async {
    final saved = loadSavedLocation();
    if (saved == null || saved.source != LocationSource.gps) {
      return (location: saved, didRefresh: false);
    }

    final permission = await _deviceLocationService.checkPermission();
    if (permission != LocationPermissionStatus.granted) {
      return (location: saved, didRefresh: false);
    }

    final coords = await _deviceLocationService.getCurrentCoarseCoordinates();
    if (coords == null) {
      return (location: saved, didRefresh: false);
    }

    final catalog = await loadCatalog();
    final nearest = catalog.findNearestCity(
      latitude: coords.latitude,
      longitude: coords.longitude,
    );
    final deviceTz = await _deviceLocationService.getDeviceTimeZoneId();
    final effectiveTz = _pickValidTimeZone(
      candidate: deviceTz,
      fallback: nearest?.timeZoneId ?? saved.timeZoneId,
    );

    final needsRefresh = shouldRefreshForLocationChange(
      previous: saved,
      newLatitude: coords.latitude,
      newLongitude: coords.longitude,
      newTimeZoneId: effectiveTz,
    );
    if (!needsRefresh) {
      return (location: saved, didRefresh: false);
    }

    final updated = UserLocation(
      cityName: nearest?.name ?? saved.cityName,
      country: nearest?.country ?? saved.country,
      countryCode: nearest?.countryCode ?? saved.countryCode,
      latitude: coords.latitude,
      longitude: coords.longitude,
      timeZoneId: effectiveTz,
      source: LocationSource.gps,
    );
    await saveLocation(updated);
    return (location: updated, didRefresh: true);
  }

  /// Requests coarse location permission (called only after rationale is shown)
  /// and resolves the nearest offline city.
  Future<({UserLocation? location, LocationPermissionStatus permissionStatus})>
      requestAndResolveGpsLocation() async {
    await markRationaleShown();
    final permission = await _deviceLocationService.requestCoarsePermission();
    if (permission != LocationPermissionStatus.granted) {
      return (location: null, permissionStatus: permission);
    }

    final coords = await _deviceLocationService.getCurrentCoarseCoordinates();
    if (coords == null) {
      return (location: null, permissionStatus: permission);
    }

    final catalog = await loadCatalog();
    final nearest = catalog.findNearestCity(
      latitude: coords.latitude,
      longitude: coords.longitude,
    );
    final deviceTz = await _deviceLocationService.getDeviceTimeZoneId();
    final effectiveTz = _pickValidTimeZone(
      candidate: deviceTz,
      fallback: nearest?.timeZoneId ?? 'UTC',
    );

    final resolved = UserLocation(
      cityName: nearest?.name ?? '${coords.latitude.toStringAsFixed(2)}, ${coords.longitude.toStringAsFixed(2)}',
      country: nearest?.country ?? '',
      countryCode: nearest?.countryCode ?? '',
      latitude: coords.latitude,
      longitude: coords.longitude,
      timeZoneId: effectiveTz,
      source: LocationSource.gps,
    );
    await saveLocation(resolved);
    return (location: resolved, permissionStatus: LocationPermissionStatus.granted);
  }

  Future<UserLocation> selectManualCity(CityEntry city) async {
    final location = UserLocation.fromCity(city, source: LocationSource.manual);
    await saveLocation(location);
    return location;
  }

  String _pickValidTimeZone({
    required String? candidate,
    required String fallback,
  }) {
    if (candidate != null && candidate.isNotEmpty) {
      TimezoneInitializer.ensureInitialized();
      try {
        return tz.getLocation(candidate).name;
      } on tz.LocationNotFoundException {
        // Fall through to nearest city's bundled IANA zone.
      }
    }
    return fallback;
  }
}

final locationRepositoryProvider = Provider<LocationRepository>(
  (ref) => LocationRepository(
    storage: ref.watch(preferencesStorageProvider),
    deviceLocationService: ref.watch(deviceLocationServiceProvider),
  ),
);
