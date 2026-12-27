import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:geolocator/geolocator.dart';

/// Simplified device location permission states.
enum LocationPermissionStatus {
  granted,
  denied,
  deniedForever,
  serviceDisabled,
}

typedef CoarseCoordinates = ({double latitude, double longitude});

/// Abstraction over platform GPS and timezone services for clean testability.
abstract interface class DeviceLocationService {
  Future<LocationPermissionStatus> checkPermission();
  Future<LocationPermissionStatus> requestCoarsePermission();
  Future<CoarseCoordinates?> getCurrentCoarseCoordinates();
  Future<String?> getDeviceTimeZoneId();
}

/// Foreground, coarse-only implementation using `geolocator` and `flutter_timezone`.
class GeolocatorDeviceLocationService implements DeviceLocationService {
  const GeolocatorDeviceLocationService();

  @override
  Future<LocationPermissionStatus> checkPermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      return LocationPermissionStatus.serviceDisabled;
    }

    final permission = await Geolocator.checkPermission();
    return _mapPermission(permission);
  }

  @override
  Future<LocationPermissionStatus> requestCoarsePermission() async {
    final enabled = await Geolocator.isLocationServiceEnabled();
    if (!enabled) {
      return LocationPermissionStatus.serviceDisabled;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    return _mapPermission(permission);
  }

  @override
  Future<CoarseCoordinates?> getCurrentCoarseCoordinates() async {
    try {
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.low,
          timeLimit: Duration(seconds: 15),
        ),
      );
      return (latitude: position.latitude, longitude: position.longitude);
    } on TimeoutException {
      return null;
    } on LocationServiceDisabledException {
      return null;
    } on PermissionDeniedException {
      return null;
    }
  }

  @override
  Future<String?> getDeviceTimeZoneId() async {
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      return info.identifier.trim().isEmpty ? null : info.identifier.trim();
    } on Object {
      return null;
    }
  }

  LocationPermissionStatus _mapPermission(LocationPermission permission) {
    switch (permission) {
      case LocationPermission.always:
      case LocationPermission.whileInUse:
        return LocationPermissionStatus.granted;
      case LocationPermission.deniedForever:
        return LocationPermissionStatus.deniedForever;
      case LocationPermission.denied:
      case LocationPermission.unableToDetermine:
        return LocationPermissionStatus.denied;
    }
  }
}

final deviceLocationServiceProvider = Provider<DeviceLocationService>(
  (ref) => const GeolocatorDeviceLocationService(),
);
