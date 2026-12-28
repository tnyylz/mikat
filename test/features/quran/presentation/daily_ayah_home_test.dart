import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/core/services/location/device_location_service.dart';
import 'package:mikat/core/services/location/location_repository.dart';
import 'package:mikat/core/services/location/user_location.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/prayer_times/presentation/prayer_schedule_providers.dart';
import 'package:mikat/features/quran/data/ayah_share_service.dart';
import 'package:mikat/features/quran/data/daily_ayah_repository.dart';
import 'package:mikat/features/quran/data/quran_repository.dart';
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

class _FakeAyahShareService implements AyahShareService {
  Uint8List? lastPngBytes;
  String? lastFileName;
  String? lastShareText;

  @override
  Future<void> shareImageBytes({
    required Uint8List pngBytes,
    required String fileName,
    required String shareText,
  }) async {
    lastPngBytes = pngBytes;
    lastFileName = fileName;
    lastShareText = shareText;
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

  testWidgets('HomeScreen hides daily ayah card when daily_ayahs.json is empty',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      LocationRepository.activeLocationKey: _istanbul.toJsonString(),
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
          dailyAyahRepositoryProvider.overrideWithValue(
            DailyAyahRepository(assetLoader: (_) async => '[]'),
          ),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('home_daily_ayah_section')), findsNothing);
  });

  testWidgets(
      'HomeScreen renders daily ayah card, navigates to surah, and shares PNG image',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      LocationRepository.activeLocationKey: _istanbul.toJsonString(),
    });
    final prefs = await SharedPreferences.getInstance();
    final storage = PreferencesStorage(prefs);
    final fakeShare = _FakeAyahShareService();

    final syntheticDailyAyahJson = jsonEncode([
      {
        'surahNumber': 18,
        'ayahNumber': 10,
        'surahNameTr': 'TEST VERİSİ SURE 18',
        'surahNameEn': 'TEST DATA SURAH 18',
        'arabicText': 'TEST VERİSİ ARAPÇA METİN',
        'translationTr': 'TEST VERİSİ TÜRKÇE MEAL',
        'translationEn': 'TEST DATA ENGLISH MEANING',
        'sourceTr': 'TEST VERİSİ MEAL KAYNAĞI',
        'sourceEn': 'TEST DATA SOURCE',
      },
    ]);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(storage),
          deviceLocationServiceProvider.overrideWithValue(
            _NoOpDeviceLocationService(),
          ),
          clockProvider.overrideWithValue(
            () => DateTime.utc(2026, 4, 15, 9, 0, 0),
          ),
          dailyAyahRepositoryProvider.overrideWithValue(
            DailyAyahRepository(assetLoader: (_) async => syntheticDailyAyahJson),
          ),
          quranRepositoryProvider.overrideWithValue(
            QuranRepository(storage: storage, assetLoader: (_) async => '[]'),
          ),
          ayahShareServiceProvider.overrideWithValue(fakeShare),
        ],
        child: const MikatApp(),
      ),
    );
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.byKey(const Key('home_daily_ayah_section')),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(find.text('TEST VERİSİ ARAPÇA METİN'), findsOneWidget);
    expect(find.text('TEST VERİSİ TÜRKÇE MEAL'), findsOneWidget);
    expect(find.text('TEST VERİSİ MEAL KAYNAĞI'), findsOneWidget);
    expect(find.text('Mîkat'), findsWidgets);

    // Tap "Paylaş" -> produces PNG bytes and invokes share service.
    await tester.tap(find.byKey(const Key('daily_ayah_share_button')));
    await tester.pump();
    await tester.runAsync(() async {
      final deadline = DateTime.now().add(const Duration(seconds: 3));
      while (fakeShare.lastPngBytes == null &&
          DateTime.now().isBefore(deadline)) {
        await Future<void>.delayed(const Duration(milliseconds: 25));
      }
    });
    await tester.pumpAndSettle();
    expect(fakeShare.lastPngBytes, isNotNull);
    expect(fakeShare.lastPngBytes!, isNotEmpty);
    expect(fakeShare.lastFileName, 'mikat_ayah_18_10.png');

    // Tap "Sureyi oku" -> opens Surah 18 route.
    await tester.tap(find.byKey(const Key('daily_ayah_read_surah_button')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quran_surah_not_found')), findsOneWidget);
  });
}
