import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/theme/app_theme.dart';
import 'package:mikat/core/services/location/location_repository.dart';
import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/calendar/domain/monthly_schedule_generator.dart';
import 'package:mikat/features/calendar/presentation/monthly_schedule_screen.dart';
import 'package:mikat/features/prayer_times/data/prayer_time_calculator.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/l10n/app_localizations.dart';

const UserLocation _istanbul = UserLocation(
  cityName: 'Istanbul',
  country: 'Turkey',
  countryCode: 'TR',
  latitude: 41.0082,
  longitude: 28.9784,
  timeZoneId: 'Europe/Istanbul',
  source: LocationSource.manual,
);

void main() {
  setUpAll(() async {
    await initializeDateFormatting('tr');
    await initializeDateFormatting('en');
  });

  test('generateMonthlyPrayerSchedule produces exact day counts', () {
    const calculator = PrayerTimeCalculator();

    final april = generateMonthlyPrayerSchedule(
      calculator: calculator,
      location: _istanbul,
      settings: const PrayerCalculationSettings(),
      year: 2026,
      month: 4,
    );
    final febNonLeap = generateMonthlyPrayerSchedule(
      calculator: calculator,
      location: _istanbul,
      settings: const PrayerCalculationSettings(),
      year: 2026,
      month: 2,
    );
    final febLeap = generateMonthlyPrayerSchedule(
      calculator: calculator,
      location: _istanbul,
      settings: const PrayerCalculationSettings(),
      year: 2024,
      month: 2,
    );

    expect(april, hasLength(30));
    expect(febNonLeap, hasLength(28));
    expect(febLeap, hasLength(29));
  });

  testWidgets('MonthlyScheduleScreen switches months forward and backward', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      LocationRepository.activeLocationKey: _istanbul.toJsonString(),
    });
    final prefs = await SharedPreferences.getInstance();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          clockProvider.overrideWithValue(
            () => DateTime.utc(2026, 4, 15, 9, 0, 0),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          locale: const Locale('tr'),
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          home: const MonthlyScheduleScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      tester.widget<Text>(find.byKey(const Key('schedule_month_label'))).data,
      contains('Nisan 2026'),
    );

    await tester.tap(find.byKey(const Key('schedule_next_month')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('schedule_month_label'))).data,
      contains('Mayıs 2026'),
    );

    await tester.tap(find.byKey(const Key('schedule_prev_month')));
    await tester.tap(find.byKey(const Key('schedule_prev_month')));
    await tester.pumpAndSettle();
    expect(
      tester.widget<Text>(find.byKey(const Key('schedule_month_label'))).data,
      contains('Mart 2026'),
    );
  });
}
