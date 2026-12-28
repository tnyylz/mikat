import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/app/app.dart';
import 'package:mikat/core/services/location/device_location_service.dart';
import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/onboarding/data/onboarding_repository.dart';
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

Map<String, String> _syntheticTestAssets() => <String, String>{
      QuranRepository.arabicAssetPath: jsonEncode([
        {
          'number': 18,
          'nameArabic': 'TEST VERİSİ SURE',
          'nameTr': 'TEST VERİSİ SURE 18',
          'nameEn': 'TEST DATA SURAH 18',
          'ayahs': [
            {'number': 1, 'text': 'TEST VERİSİ METİN 1'},
            {'number': 2, 'text': 'TEST VERİSİ METİN 2'},
          ],
        },
      ]),
      QuranRepository.turkishAssetPath: jsonEncode([
        {
          'number': 18,
          'nameTr': 'TEST VERİSİ SURE 18',
          'ayahs': [
            {'number': 1, 'text': 'TEST VERİSİ MEAL 1'},
            {'number': 2, 'text': 'TEST VERİSİ MEAL 2'},
          ],
        },
      ]),
      QuranRepository.englishAssetPath: jsonEncode([
        {
          'number': 18,
          'nameEn': 'TEST DATA SURAH 18',
          'ayahs': [
            {'number': 1, 'text': 'TEST DATA TRANSLATION 1'},
            {'number': 2, 'text': 'TEST DATA TRANSLATION 2'},
          ],
        },
      ]),
    };

void main() {
  testWidgets('QuranScreen shows empty state when bundled data is empty', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      OnboardingRepository.completedKey: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final storage = PreferencesStorage(prefs);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(storage),
          deviceLocationServiceProvider.overrideWithValue(
            _NoOpDeviceLocationService(),
          ),
          quranRepositoryProvider.overrideWithValue(
            QuranRepository(
              storage: storage,
              assetLoader: (_) async => '[]',
            ),
          ),
        ],
        child: const MikatApp(locale: Locale('tr')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Kur'an"));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('quran_empty_state')), findsOneWidget);
  });

  testWidgets(
      'QuranScreen and QuranSurahScreen support RTL, font size, translation toggle, bookmark, and last read',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      SettingsRepository.languageKey: 'tr',
      OnboardingRepository.completedKey: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final storage = PreferencesStorage(prefs);
    final assets = _syntheticTestAssets();
    final repo = QuranRepository(
      storage: storage,
      assetLoader: (path) async => assets[path]!,
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(storage),
          deviceLocationServiceProvider.overrideWithValue(
            _NoOpDeviceLocationService(),
          ),
          quranRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MikatApp(locale: Locale('tr')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Kur'an"));
    await tester.pumpAndSettle();

    expect(find.text('TEST VERİSİ SURE 18'), findsOneWidget);
    await tester.tap(find.byKey(const Key('quran_surah_tile_18')));
    await tester.pumpAndSettle();

    // RTL directionality on Arabic text.
    final arabicText = tester.widget<Text>(
      find.byKey(const Key('quran_arabic_1')),
    );
    final initialSize = arabicText.style!.fontSize!;
    expect(arabicText.textAlign, TextAlign.right);

    // Increase font size.
    await tester.tap(find.byKey(const Key('quran_font_increase')));
    await tester.pumpAndSettle();
    final enlargedText = tester.widget<Text>(
      find.byKey(const Key('quran_arabic_1')),
    );
    expect(enlargedText.style!.fontSize!, greaterThan(initialSize));

    // Toggle translation off and back on.
    expect(find.byKey(const Key('quran_translation_1')), findsOneWidget);
    await tester.tap(find.byKey(const Key('quran_translation_toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quran_translation_1')), findsNothing);
    await tester.tap(find.byKey(const Key('quran_translation_toggle')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('quran_translation_1')), findsOneWidget);

    // Bookmark ayah 2 and mark ayah 1 as last read.
    await tester.tap(find.byKey(const Key('quran_bookmark_ayah_2')));
    await tester.tap(find.byKey(const Key('quran_ayah_card_1')));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('quran_continue_card')), findsOneWidget);
    expect(find.byKey(const Key('quran_bookmark_card')), findsOneWidget);
  });

  testWidgets('QuranSurahScreen auto-scrolls to saved lastRead ayah', (
    WidgetTester tester,
  ) async {
    SharedPreferences.setMockInitialValues({
      OnboardingRepository.completedKey: true,
      QuranRepository.preferencesKey: jsonEncode({
        'arabicFontSize': 24.0,
        'showTranslation': true,
        'lastRead': {'surahNumber': 2, 'ayahNumber': 25},
      }),
    });
    final prefs = await SharedPreferences.getInstance();
    final storage = PreferencesStorage(prefs);

    final ayahs = [
      for (var i = 1; i <= 30; i++) {'number': i, 'text': 'TEST VERİSİ AR $i'},
    ];
    final fakeAssets = <String, String>{
      QuranRepository.arabicAssetPath: jsonEncode([
        {
          'number': 2,
          'nameArabic': 'TEST VERİSİ',
          'nameTr': 'TEST VERİSİ SURE 2',
          'nameEn': 'TEST DATA SURAH 2',
          'ayahs': ayahs,
        },
      ]),
      QuranRepository.turkishAssetPath: jsonEncode([
        {
          'number': 2,
          'nameTr': 'TEST VERİSİ SURE 2',
          'ayahs': [
            for (var i = 1; i <= 30; i++)
              {'number': i, 'text': 'TEST VERİSİ TR $i'},
          ],
        },
      ]),
      QuranRepository.englishAssetPath: '[]',
    };

    final repo = QuranRepository(
      storage: storage,
      assetLoader: (path) async => fakeAssets[path] ?? '[]',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(storage),
          quranRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MikatApp(locale: Locale('tr')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Kur'an"));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quran_surah_tile_2')));
    await tester.pumpAndSettle();

    expect(find.byKey(const Key('quran_ayah_card_25')), findsOneWidget);
  });

  testWidgets(
      'supports multiple bookmarks across surahs and per-surah lastRead',
      (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({
      OnboardingRepository.completedKey: true,
    });
    final prefs = await SharedPreferences.getInstance();
    final storage = PreferencesStorage(prefs);

    final fakeAssets = <String, String>{
      QuranRepository.arabicAssetPath: jsonEncode([
        {
          'number': 1,
          'nameArabic': 'TEST 1',
          'nameTr': 'TEST SURE 1',
          'nameEn': 'TEST SURAH 1',
          'ayahs': [
            for (var i = 1; i <= 5; i++) {'number': i, 'text': 'AR 1:$i'},
          ],
        },
        {
          'number': 2,
          'nameArabic': 'TEST 2',
          'nameTr': 'TEST SURE 2',
          'nameEn': 'TEST SURAH 2',
          'ayahs': [
            for (var i = 1; i <= 5; i++) {'number': i, 'text': 'AR 2:$i'},
          ],
        },
      ]),
      QuranRepository.turkishAssetPath: '[]',
      QuranRepository.englishAssetPath: '[]',
    };

    final repo = QuranRepository(
      storage: storage,
      assetLoader: (path) async => fakeAssets[path] ?? '[]',
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          preferencesStorageProvider.overrideWithValue(storage),
          quranRepositoryProvider.overrideWithValue(repo),
        ],
        child: const MikatApp(locale: Locale('tr')),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text("Kur'an"));
    await tester.pumpAndSettle();

    // Bookmark and mark lastRead in Surah 1.
    await tester.tap(find.byKey(const Key('quran_surah_tile_1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quran_bookmark_ayah_2')));
    await tester.tap(find.byKey(const Key('quran_ayah_card_3')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Bookmark and mark lastRead in Surah 2.
    await tester.tap(find.byKey(const Key('quran_surah_tile_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('quran_bookmark_ayah_1')));
    await tester.tap(find.byKey(const Key('quran_ayah_card_2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    // Both bookmarks are shown on QuranScreen!
    expect(find.byKey(const Key('quran_bookmark_card')), findsOneWidget);
    expect(find.byKey(const Key('quran_bookmark_card_2_1')), findsOneWidget);

    // Re-opening Surah 1 still remembers ayah 3 as lastRead for Surah 1.
    final loadedPrefs = repo.loadPreferences();
    expect(loadedPrefs.lastReadAyahForSurah(1), 3);
    expect(loadedPrefs.lastReadAyahForSurah(2), 2);
    expect(loadedPrefs.bookmarks, hasLength(2));
  });
}
