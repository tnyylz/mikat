import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'city_catalog.dart';
import 'city_entry.dart';
import 'device_location_service.dart';
import 'location_repository.dart';
import 'user_location.dart';

/// Current state of the user's selected or GPS-resolved location.
class LocationState {
  const LocationState({
    this.activeLocation,
    this.isBusy = false,
    this.didRefreshOnOpen = false,
    this.lastPermissionStatus,
  });

  final UserLocation? activeLocation;
  final bool isBusy;
  final bool didRefreshOnOpen;
  final LocationPermissionStatus? lastPermissionStatus;

  LocationState copyWith({
    UserLocation? activeLocation,
    bool? isBusy,
    bool? didRefreshOnOpen,
    LocationPermissionStatus? lastPermissionStatus,
    bool clearPermissionStatus = false,
  }) {
    return LocationState(
      activeLocation: activeLocation ?? this.activeLocation,
      isBusy: isBusy ?? this.isBusy,
      didRefreshOnOpen: didRefreshOnOpen ?? this.didRefreshOnOpen,
      lastPermissionStatus: clearPermissionStatus
          ? null
          : (lastPermissionStatus ?? this.lastPermissionStatus),
    );
  }
}

/// Manages active location, foreground refresh checks, and manual city picks.
class LocationController extends Notifier<LocationState> {
  @override
  LocationState build() {
    final saved = ref.watch(locationRepositoryProvider).loadSavedLocation();
    return LocationState(activeLocation: saved);
  }

  Future<bool> refreshOnAppOpen() async {
    final result = await ref.read(locationRepositoryProvider).refreshOnAppOpen();
    state = state.copyWith(
      activeLocation: result.location,
      didRefreshOnOpen: result.didRefresh,
    );
    return result.didRefresh;
  }

  Future<UserLocation?> useApproximateGpsLocation() async {
    state = state.copyWith(isBusy: true, clearPermissionStatus: true);
    final result = await ref
        .read(locationRepositoryProvider)
        .requestAndResolveGpsLocation();
    state = state.copyWith(
      activeLocation: result.location ?? state.activeLocation,
      isBusy: false,
      lastPermissionStatus: result.permissionStatus,
    );
    return result.location;
  }

  Future<UserLocation> selectManualCity(CityEntry city) async {
    final selected =
        await ref.read(locationRepositoryProvider).selectManualCity(city);
    state = state.copyWith(
      activeLocation: selected,
      isBusy: false,
      clearPermissionStatus: true,
    );
    return selected;
  }
}

final locationControllerProvider =
    NotifierProvider<LocationController, LocationState>(
  LocationController.new,
);

final cityCatalogProvider = FutureProvider<CityCatalog>(
  (ref) => ref.watch(locationRepositoryProvider).loadCatalog(),
);
