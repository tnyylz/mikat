import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/core/services/location/city_catalog.dart';
import 'package:mikat/core/services/location/city_entry.dart';
import 'package:mikat/core/services/location/device_location_service.dart';
import 'package:mikat/core/services/location/location_repository.dart';
import 'package:mikat/core/services/location/presentation/city_picker_screen.dart';
import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/l10n/app_localizations.dart';

class _FakeDeviceLocationService implements DeviceLocationService {
  _FakeDeviceLocationService({
    this.permission = LocationPermissionStatus.granted,
    this.coordinates,
    this.timeZoneId,
  });

  LocationPermissionStatus permission;
  CoarseCoordinates? coordinates;
  String? timeZoneId;
  int checkCount = 0;
  int requestCount = 0;

  @override
  Future<LocationPermissionStatus> checkPermission() async {
    checkCount++;
    return permission;
  }

  @override
  Future<LocationPermissionStatus> requestCoarsePermission() async {
    requestCount++;
    return permission;
  }

  @override
  Future<CoarseCoordinates?> getCurrentCoarseCoordinates() async => coordinates;

  @override
  Future<String?> getDeviceTimeZoneId() async => timeZoneId;
}

final CityCatalog _testCatalog = CityCatalog(const [
  CityEntry(
    name: 'Istanbul',
    country: 'Turkey',
    countryCode: 'TR',
    latitude: 41.01384,
    longitude: 28.94966,
    timeZoneId: 'Europe/Istanbul',
  ),
  CityEntry(
    name: 'Bursa',
    country: 'Turkey',
    countryCode: 'TR',
    latitude: 40.19559,
    longitude: 29.06013,
    timeZoneId: 'Europe/Istanbul',
  ),
  CityEntry(
    name: 'London',
    country: 'United Kingdom',
    countryCode: 'GB',
    latitude: 51.50853,
    longitude: -0.12574,
    timeZoneId: 'Europe/London',
  ),
]);

void main() {
  group('LocationRepository refreshOnAppOpen', () {
    test('does not request permission when no location is saved', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeDevice = _FakeDeviceLocationService();
      final repo = LocationRepository(
        storage: PreferencesStorage(prefs),
        deviceLocationService: fakeDevice,
        catalogLoader: () async => _testCatalog,
      );

      final result = await repo.refreshOnAppOpen();

      expect(result.location, isNull);
      expect(result.didRefresh, isFalse);
      expect(fakeDevice.requestCount, 0);
      expect(fakeDevice.checkCount, 0);
    });

    test('skips refresh when GPS moved <= 25 km in same timezone', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeDevice = _FakeDeviceLocationService(
        coordinates: (latitude: 41.05, longitude: 28.96),
        timeZoneId: 'Europe/Istanbul',
      );
      final repo = LocationRepository(
        storage: PreferencesStorage(prefs),
        deviceLocationService: fakeDevice,
        catalogLoader: () async => _testCatalog,
      );
      await repo.saveLocation(
        const UserLocation(
          cityName: 'Istanbul',
          country: 'Turkey',
          countryCode: 'TR',
          latitude: 41.01384,
          longitude: 28.94966,
          timeZoneId: 'Europe/Istanbul',
          source: LocationSource.gps,
        ),
      );

      final result = await repo.refreshOnAppOpen();

      expect(result.didRefresh, isFalse);
      expect(result.location?.cityName, 'Istanbul');
    });

    test('refreshes to nearest city when GPS moved > 25 km', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeDevice = _FakeDeviceLocationService(
        coordinates: (latitude: 40.19559, longitude: 29.06013),
        timeZoneId: 'Europe/Istanbul',
      );
      final repo = LocationRepository(
        storage: PreferencesStorage(prefs),
        deviceLocationService: fakeDevice,
        catalogLoader: () async => _testCatalog,
      );
      await repo.saveLocation(
        const UserLocation(
          cityName: 'Istanbul',
          country: 'Turkey',
          countryCode: 'TR',
          latitude: 41.01384,
          longitude: 28.94966,
          timeZoneId: 'Europe/Istanbul',
          source: LocationSource.gps,
        ),
      );

      final result = await repo.refreshOnAppOpen();

      expect(result.didRefresh, isTrue);
      expect(result.location?.cityName, 'Bursa');
      expect(repo.loadSavedLocation()?.cityName, 'Bursa');
    });

    test('refreshes when timezone changed', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final fakeDevice = _FakeDeviceLocationService(
        coordinates: (latitude: 51.50853, longitude: -0.12574),
        timeZoneId: 'Europe/London',
      );
      final repo = LocationRepository(
        storage: PreferencesStorage(prefs),
        deviceLocationService: fakeDevice,
        catalogLoader: () async => _testCatalog,
      );
      await repo.saveLocation(
        const UserLocation(
          cityName: 'Istanbul',
          country: 'Turkey',
          countryCode: 'TR',
          latitude: 41.01384,
          longitude: 28.94966,
          timeZoneId: 'Europe/Istanbul',
          source: LocationSource.gps,
        ),
      );

      final result = await repo.refreshOnAppOpen();

      expect(result.didRefresh, isTrue);
      expect(result.location?.cityName, 'London');
      expect(result.location?.timeZoneId, 'Europe/London');
    });
  });

  testWidgets(
      'CityPickerScreen shows rationale before permission and supports manual fallback on denial',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final fakeDevice = _FakeDeviceLocationService(
      permission: LocationPermissionStatus.denied,
    );
    final repo = LocationRepository(
      storage: PreferencesStorage(prefs),
      deviceLocationService: fakeDevice,
      catalogLoader: () async => _testCatalog,
    );
    UserLocation? resolved;

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          deviceLocationServiceProvider.overrideWithValue(fakeDevice),
          locationRepositoryProvider.overrideWithValue(repo),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: CityPickerScreen(
            onLocationResolved: (location) => resolved = location,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    // Rationale is displayed before any permission prompt is requested.
    expect(find.text('Yaklaşık Konum'), findsOneWidget);
    expect(fakeDevice.requestCount, 0);

    // User taps GPS button; permission is denied -> notice appears.
    await tester.tap(find.byKey(const Key('use_gps_location_button')));
    await tester.pumpAndSettle();
    expect(fakeDevice.requestCount, 1);
    expect(
      find.text(
        'Konum erişimi kullanılamıyor. Şehrinizi aşağıdan arayarak elle seçebilirsiniz.',
      ),
      findsOneWidget,
    );

    // User searches and picks Bursa manually.
    await tester.enterText(find.byKey(const Key('city_search_field')), 'Bursa');
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(ListTile, 'Bursa'));
    await tester.pumpAndSettle();

    expect(resolved?.cityName, 'Bursa');
    expect(resolved?.source, LocationSource.manual);
    expect(repo.loadSavedLocation()?.cityName, 'Bursa');
  });
}
