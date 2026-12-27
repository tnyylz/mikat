import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/quran/data/quran_repository.dart';
import 'package:mikat/features/quran/domain/quran_preferences.dart';

void main() {
  group('Bundled Quran assets (Tanzil verbatim + TR/EN)', () {
    test('bundled JSON files load all 114 surahs and 6236 ayahs verbatim',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final repo = QuranRepository(
        storage: PreferencesStorage(prefs),
        assetLoader: (path) async => File(path).readAsStringSync(),
      );

      final surahs = await repo.loadAllSurahs();
      expect(surahs, hasLength(114));
      final totalAyahs =
          surahs.fold<int>(0, (sum, s) => sum + s.ayahs.length);
      expect(totalAyahs, 6236);
      expect(surahs.first.summary.number, 1);
      expect(surahs.first.ayahs, hasLength(7));
      expect(surahs.first.ayahs.first.turkishTranslation, isNotEmpty);
      expect(surahs.first.ayahs.first.englishTranslation, isNotEmpty);
    });
  });

  group('QuranRepository with synthetic test data', () {
    test('preserves Arabic text verbatim and merges TR/EN translations',
        () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();

      final fakeAssets = <String, String>{
        QuranRepository.arabicAssetPath: jsonEncode([
          {
            'number': 1,
            'nameArabic': 'TEST VERİSİ AR',
            'nameTr': 'TEST VERİSİ 1',
            'nameEn': 'TEST DATA 1',
            'ayahs': [
              {'number': 1, 'text': '  TEST VERİSİ AYET 1  '},
            ],
          },
        ]),
        QuranRepository.turkishAssetPath: jsonEncode([
          {
            'number': 1,
            'nameTr': 'TEST VERİSİ SURE 1',
            'ayahs': [
              {'number': 1, 'text': 'TEST VERİSİ MEAL TR 1'},
            ],
          },
        ]),
        QuranRepository.englishAssetPath: jsonEncode([
          {
            'number': 1,
            'nameEn': 'TEST DATA SURAH 1',
            'ayahs': [
              {'number': 1, 'text': 'TEST DATA EN 1'},
            ],
          },
        ]),
      };

      final repo = QuranRepository(
        storage: PreferencesStorage(prefs),
        assetLoader: (path) async => fakeAssets[path]!,
      );

      final surah = await repo.loadSurah(1);
      expect(surah, isNotNull);
      expect(surah!.summary.nameTr, 'TEST VERİSİ SURE 1');
      expect(surah.summary.nameEn, 'TEST DATA SURAH 1');
      expect(surah.ayahs, hasLength(1));
      // Verbatim preservation (including leading/trailing whitespace if present).
      expect(surah.ayahs.first.arabicText, '  TEST VERİSİ AYET 1  ');
      expect(surah.ayahs.first.turkishTranslation, 'TEST VERİSİ MEAL TR 1');
      expect(surah.ayahs.first.englishTranslation, 'TEST DATA EN 1');
    });

    test('persists and restores reader preferences', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final repo = QuranRepository(storage: PreferencesStorage(prefs));

      const updated = QuranReaderPreferences(
        arabicFontSize: 32.0,
        showTranslation: false,
        lastRead: QuranReadingPosition(surahNumber: 18, ayahNumber: 10),
        bookmarks: [QuranReadingPosition(surahNumber: 18, ayahNumber: 5)],
      );
      await repo.savePreferences(updated);

      final loaded = repo.loadPreferences();
      expect(loaded.arabicFontSize, 32.0);
      expect(loaded.showTranslation, isFalse);
      expect(loaded.lastRead, const QuranReadingPosition(surahNumber: 18, ayahNumber: 10));
      expect(loaded.bookmark, const QuranReadingPosition(surahNumber: 18, ayahNumber: 5));
    });
  });
}
