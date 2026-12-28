import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/app/theme/app_colors.dart';
import 'package:mikat/core/services/location/device_location_service.dart';
import 'package:mikat/core/services/location/location_repository.dart';
import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/onboarding/data/onboarding_repository.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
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

const UserLocation _istanbul = UserLocation(
  cityName: 'Istanbul',
  country: 'Turkey',
  countryCode: 'TR',
  latitude: 41.01384,
  longitude: 28.94966,
  timeZoneId: 'Europe/Istanbul',
  source: LocationSource.manual,
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr');
    await initializeDateFormatting('en');
  });

  testWidgets('HomeScreen prompts for location when none is saved', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      OnboardingRepository.completedKey: true,
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          deviceLocationServiceProvider.overrideWithValue(
            _NoOpDeviceLocationService(),
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_select_location_button')), findsOneWidget);
    expect(find.byKey(const Key('home_countdown_card')), findsNothing);
  });

  testWidgets(
      'HomeScreen renders dashboard ring, Quick Access, and opens DailyPrayerTimesScreen with kerahat',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      LocationRepository.activeLocationKey: _istanbul.toJsonString(),
    });
    final prefs = await SharedPreferences.getInstance();
    // 2026-04-15 09:00 UTC == 12:00 Europe/Istanbul (before Dhuhr).
    final fixedNow = DateTime.utc(2026, 4, 15, 9, 0, 0);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          deviceLocationServiceProvider.overrideWithValue(
            _NoOpDeviceLocationService(),
          ),
          clockProvider.overrideWithValue(() => fixedNow),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Istanbul, Turkey'), findsOneWidget);
    expect(find.textContaining('Nisan'), findsOneWidget);
    expect(find.textContaining('1447'), findsOneWidget);
    expect(find.byKey(const Key('home_countdown_card')), findsOneWidget);
    expect(find.byKey(const Key('home_countdown_text')), findsOneWidget);

    // Tap circular countdown card -> opens DailyPrayerTimesScreen.
    await tester.tap(find.byKey(const Key('home_countdown_card')));
    await tester.pumpAndSettle();

    for (final prayer in ['fajr', 'sunrise', 'dhuhr', 'asr', 'maghrib', 'isha']) {
      await tester.scrollUntilVisible(
        find.byKey(Key('prayer_row_$prayer')),
        120,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.byKey(Key('prayer_row_$prayer')), findsOneWidget);
    }

    await tester.scrollUntilVisible(
      find.byKey(const Key('prayer_row_dhuhr')),
      -120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    // Dhuhr is the next prayer -> must have the vibrant emerald border (width 2.0).
    final dhuhrCard = tester.widget<Card>(find.byKey(const Key('prayer_row_dhuhr')));
    final dhuhrShape = dhuhrCard.shape! as RoundedRectangleBorder;
    expect(dhuhrShape.side.color, AppColors.emerald);
    expect(dhuhrShape.side.width, 2.0);

    // Non-next rows do not have the active emerald border.
    await tester.scrollUntilVisible(
      find.byKey(const Key('prayer_row_fajr')),
      -120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final fajrCard = tester.widget<Card>(find.byKey(const Key('prayer_row_fajr')));
    final fajrShape = fajrCard.shape! as RoundedRectangleBorder;
    expect(fajrShape.side.width, 1.0);

    // Kerahat section is visible on DailyPrayerTimesScreen.
    await tester.scrollUntilVisible(
      find.byKey(const Key('kerahat_section')),
      -120,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byKey(const Key('kerahat_section')), findsOneWidget);
  });

  testWidgets(
      'Calculation settings update Asr (Hanafi) and Dhuhr offset on DailyPrayerTimesScreen',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      LocationRepository.activeLocationKey: _istanbul.toJsonString(),
    });
    final prefs = await SharedPreferences.getInstance();
    final fixedNow = DateTime.utc(2026, 4, 15, 9, 0, 0);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          deviceLocationServiceProvider.overrideWithValue(
            _NoOpDeviceLocationService(),
          ),
          clockProvider.overrideWithValue(() => fixedNow),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('home_countdown_card')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('prayer_time_dhuhr')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    final initialDhuhr = tester
        .widget<Text>(find.byKey(const Key('prayer_time_dhuhr')))
        .data!;
    await tester.scrollUntilVisible(
      find.byKey(const Key('prayer_time_asr')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final initialAsr = tester
        .widget<Text>(find.byKey(const Key('prayer_time_asr')))
        .data!;

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('nav_tab_profile')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('profile_open_settings_tile')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('settings_calculation_tile')),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('settings_calculation_tile')));
    await tester.pumpAndSettle();

    await tester.tap(find.byKey(const Key('asr_option_hanafi')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byKey(const Key('adjust_inc_dhuhr')),
      150,
      scrollable: find.byType(Scrollable).last,
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('adjust_inc_dhuhr')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ana Sayfa'));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('home_countdown_card')));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('prayer_time_dhuhr')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final updatedDhuhr = tester
        .widget<Text>(find.byKey(const Key('prayer_time_dhuhr')))
        .data!;
    await tester.scrollUntilVisible(
      find.byKey(const Key('prayer_time_asr')),
      120,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    final updatedAsr = tester
        .widget<Text>(find.byKey(const Key('prayer_time_asr')))
        .data!;

    expect(updatedDhuhr, isNot(initialDhuhr));
    expect(updatedAsr, isNot(initialAsr));
  });
}
