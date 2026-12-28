import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/core/services/location/city_catalog.dart';
import 'package:mikat/core/services/location/city_entry.dart';
import 'package:mikat/core/services/location/device_location_service.dart';
import 'package:mikat/core/services/location/location_controller.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/home/presentation/home_screen.dart';
import 'package:mikat/features/onboarding/data/onboarding_repository.dart';
import 'package:mikat/features/onboarding/presentation/onboarding_screen.dart';
import 'package:mikat/features/settings/data/settings_repository.dart';

class _NoOpDeviceLocationService implements DeviceLocationService {
  @override
  Future<LocationPermissionStatus> checkPermission() async =>
      LocationPermissionStatus.denied;

  @override
  Future<LocationPermissionStatus> requestCoarsePermission() async =>
      LocationPermissionStatus.denied;

  @override
  Future<CoarseCoordinates?> getCurrentCoarseCoordinates() async => null;

  @override
  Future<String?> getDeviceTimeZoneId() async => 'Europe/Istanbul';
}

void main() {
  testWidgets(
      'first launch opens OnboardingScreen, lets user pick city, and continues to HomeScreen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
    });
    final prefs = await SharedPreferences.getInstance();

    final fakeCatalog = CityCatalog(const [
      CityEntry(
        name: 'Istanbul',
        country: 'Turkey',
        countryCode: 'TR',
        latitude: 41.01384,
        longitude: 28.94966,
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

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          deviceLocationServiceProvider.overrideWithValue(
            _NoOpDeviceLocationService(),
          ),
          cityCatalogProvider.overrideWith((ref) async => fakeCatalog),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);

    final istanbulChip = find.byKey(const Key('onboarding_preset_Istanbul'));
    await tester.scrollUntilVisible(
      istanbulChip,
      150,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.tap(istanbulChip);
    await tester.pumpAndSettle();
    expect(find.text('Istanbul, Turkey'), findsOneWidget);

    await tester.tap(find.byKey(const Key('onboarding_continue_button')));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(prefs.getBool(OnboardingRepository.completedKey), isTrue);
  });

  testWidgets('skip action completes onboarding without location', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'en',
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          cityCatalogProvider.overrideWith(
            (ref) async => CityCatalog(const []),
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(OnboardingScreen), findsOneWidget);
    await tester.tap(find.byKey(const Key('onboarding_skip_button')));
    await tester.pumpAndSettle();

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(prefs.getBool(OnboardingRepository.completedKey), isTrue);
  });
}
