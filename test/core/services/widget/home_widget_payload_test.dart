import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/core/services/location/device_location_service.dart';
import 'package:mikat/core/services/location/location_repository.dart';
import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/core/services/widget/daily_verse_lock_screen_service.dart';
import 'package:mikat/core/services/widget/home_widget_payload_builder.dart';
import 'package:mikat/core/services/widget/home_widget_sync_service.dart';
import 'package:mikat/features/prayer_times/data/prayer_time_calculator.dart';
import 'package:mikat/features/prayer_times/domain/prayer_calculation_settings.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/quran/domain/daily_ayah.dart';
import 'package:mikat/features/settings/data/settings_repository.dart';
import 'package:mikat/l10n/app_localizations.dart';
import 'package:mikat/l10n/app_localizations_tr.dart';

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

class _FakeHomeWidgetSyncService implements HomeWidgetSyncService {
  int syncCount = 0;
  UserLocation? lastLocation;

  @override
  Future<void> sync({
    required UserLocation? location,
    required PrayerCalculationSettings calculationSettings,
    required AppLocalizations l10n,
    required DateTime nowInstant,
  }) async {
    syncCount++;
    lastLocation = location;
  }
}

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

  group('HomeWidgetPayloadBuilder', () {
    const calculator = PrayerTimeCalculator();

    test('returns empty entries when location is null', () {
      final raw = HomeWidgetPayloadBuilder.buildJson(
        calculator: calculator,
        location: null,
        calculationSettings: const PrayerCalculationSettings(),
        l10n: AppLocalizationsTr(),
        nowInstant: DateTime.utc(2026, 4, 15, 9, 0, 0),
      );

      final map = jsonDecode(raw) as Map<String, dynamic>;
      expect(map['city'], 'Mîkat');
      expect(map['entries'], isEmpty);
    });

    test('builds strictly future ordered prayer entries with epochMs', () {
      final now = DateTime.utc(2026, 4, 15, 9, 0, 0);
      final raw = HomeWidgetPayloadBuilder.buildJson(
        calculator: calculator,
        location: _istanbul,
        calculationSettings: const PrayerCalculationSettings(),
        l10n: AppLocalizationsTr(),
        nowInstant: now,
        daysAhead: 2,
      );

      final map = jsonDecode(raw) as Map<String, dynamic>;
      expect(map['city'], 'Istanbul');

      final entries = (map['entries'] as List<dynamic>)
          .cast<Map<String, dynamic>>();
      expect(entries, isNotEmpty);
      expect(entries.first['label'], 'Öğle');

      var prevEpoch = now.millisecondsSinceEpoch;
      for (final entry in entries) {
        final epoch = (entry['epochMs'] as num).toInt();
        expect(epoch, greaterThan(prevEpoch));
        prevEpoch = epoch;
      }
    });
  });

  group('AndroidDailyVerseLockScreenService', () {
    test('builds fallback payload when daily ayah is null', () {
      final raw = AndroidDailyVerseLockScreenService.buildWidgetPayload(
        ayah: null,
        l10n: AppLocalizationsTr(),
        localeCode: 'tr',
      );
      final map = jsonDecode(raw) as Map<String, dynamic>;
      expect(map['badge'], AppLocalizationsTr().homeDailyAyahTitle);
      expect(map['arabic'], isEmpty);
      expect(map['surah'], 'Mîkat');
    });

    test('builds localized lock-screen verse payload without Turkish case corruption', () {
      const ayah = DailyAyah(
        surahNumber: 18,
        ayahNumber: 10,
        surahNameTr: 'Kehf',
        surahNameEn: 'Al-Kahf',
        arabicText: 'رَبَّنَا آتِنَا',
        translationTr: 'Rabbimiz! Bize rahmet ver.',
        translationEn: 'Our Lord, grant us mercy.',
        sourceTr: 'Kehf 18:10',
        sourceEn: 'Al-Kahf 18:10',
      );

      final raw = AndroidDailyVerseLockScreenService.buildWidgetPayload(
        ayah: ayah,
        l10n: AppLocalizationsTr(),
        localeCode: 'tr',
      );
      final map = jsonDecode(raw) as Map<String, dynamic>;
      expect(map['badge'], 'Günün Ayeti • 18:10');
      expect(map['arabic'], 'رَبَّنَا آتِنَا');
      expect(map['translation'], 'Rabbimiz! Bize rahmet ver.');
      expect(map['surah'], 'Kehf • Mîkat');
    });
  });

  testWidgets('MikatApp triggers HomeWidgetSyncService on startup', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      LocationRepository.activeLocationKey: _istanbul.toJsonString(),
    });
    final prefs = await SharedPreferences.getInstance();
    final fakeSync = _FakeHomeWidgetSyncService();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(
            PreferencesStorage(prefs),
          ),
          deviceLocationServiceProvider.overrideWithValue(
            _NoOpDeviceLocationService(),
          ),
          clockProvider.overrideWithValue(
            () => DateTime.utc(2026, 4, 15, 9, 0, 0),
          ),
          homeWidgetSyncServiceProvider.overrideWithValue(fakeSync),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(fakeSync.syncCount, greaterThanOrEqualTo(1));
    expect(fakeSync.lastLocation?.cityName, 'Istanbul');
  });
}
