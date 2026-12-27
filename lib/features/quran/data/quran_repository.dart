import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/core/services/storage/preferences_storage.dart';
import 'package:mikat/features/quran/domain/quran_models.dart';
import 'package:mikat/features/quran/domain/quran_preferences.dart';

typedef QuranAssetLoader = Future<String> Function(String assetPath);

/// Loads offline Quran JSON assets verbatim and persists reader preferences.
class QuranRepository {
  QuranRepository({
    required this._storage,
    QuranAssetLoader? assetLoader,
  }) : _assetLoader = assetLoader ?? rootBundle.loadString;

  static const String arabicAssetPath = 'assets/data/quran_ar.json';
  static const String turkishAssetPath = 'assets/data/quran_tr.json';
  static const String englishAssetPath = 'assets/data/quran_en.json';
  static const String preferencesKey = 'quran.reader_preferences';

  final PreferencesStorage _storage;
  final QuranAssetLoader _assetLoader;
  List<QuranSurah>? _cachedSurahs;

  Future<List<QuranSurah>> loadAllSurahs() async {
    if (_cachedSurahs != null) return _cachedSurahs!;

    final arRaw = await _assetLoader(arabicAssetPath);
    final trRaw = await _assetLoader(turkishAssetPath);
    final enRaw = await _assetLoader(englishAssetPath);

    final arList = _decodeSurahList(arRaw);
    if (arList.isEmpty) {
      return _cachedSurahs = const <QuranSurah>[];
    }

    final trMap = _indexTranslations(_decodeSurahList(trRaw));
    final enMap = _indexTranslations(_decodeSurahList(enRaw));

    final result = <QuranSurah>[];
    for (final surahMap in arList) {
      final surahNumber = (surahMap['number'] as num).toInt();
      final trSurah = trMap[surahNumber];
      final enSurah = enMap[surahNumber];

      final nameArabic = (surahMap['nameArabic'] as String?) ?? '';
      final nameTr = (trSurah?['nameTr'] as String?) ??
          (surahMap['nameTr'] as String?) ??
          'Surah $surahNumber';
      final nameEn = (enSurah?['nameEn'] as String?) ??
          (surahMap['nameEn'] as String?) ??
          'Surah $surahNumber';

      final rawAyahs = (surahMap['ayahs'] as List<dynamic>?) ?? const <dynamic>[];
      final trAyahs = _indexAyahs(trSurah?['ayahs'] as List<dynamic>?);
      final enAyahs = _indexAyahs(enSurah?['ayahs'] as List<dynamic>?);

      final ayahs = <QuranAyah>[];
      for (final rawAyah in rawAyahs) {
        final ayahMap = rawAyah as Map<String, dynamic>;
        final ayahNumber = (ayahMap['number'] as num).toInt();
        // Keep Arabic text strictly verbatim without trimming or modifying.
        final arabicText = ayahMap['text'] as String;
        ayahs.add(
          QuranAyah(
            surahNumber: surahNumber,
            ayahNumber: ayahNumber,
            arabicText: arabicText,
            turkishTranslation: trAyahs[ayahNumber],
            englishTranslation: enAyahs[ayahNumber],
          ),
        );
      }

      result.add(
        QuranSurah(
          summary: QuranSurahSummary(
            number: surahNumber,
            nameArabic: nameArabic,
            nameTr: nameTr,
            nameEn: nameEn,
            ayahCount: ayahs.length,
          ),
          ayahs: ayahs,
        ),
      );
    }

    return _cachedSurahs = List<QuranSurah>.unmodifiable(result);
  }

  Future<List<QuranSurahSummary>> loadSurahSummaries() async {
    final surahs = await loadAllSurahs();
    return surahs.map((s) => s.summary).toList(growable: false);
  }

  Future<QuranSurah?> loadSurah(int surahNumber) async {
    final surahs = await loadAllSurahs();
    for (final surah in surahs) {
      if (surah.summary.number == surahNumber) {
        return surah;
      }
    }
    return null;
  }

  QuranReaderPreferences loadPreferences() {
    return QuranReaderPreferences.tryParseJsonString(
      _storage.getString(preferencesKey),
    );
  }

  Future<void> savePreferences(QuranReaderPreferences preferences) async {
    await _storage.setString(preferencesKey, preferences.toJsonString());
  }

  List<Map<String, dynamic>> _decodeSurahList(String raw) {
    if (raw.trim().isEmpty) return const <Map<String, dynamic>>[];
    final decoded = jsonDecode(raw) as List<dynamic>;
    return decoded.cast<Map<String, dynamic>>();
  }

  Map<int, Map<String, dynamic>> _indexTranslations(
    List<Map<String, dynamic>> list,
  ) {
    final map = <int, Map<String, dynamic>>{};
    for (final item in list) {
      final number = (item['number'] as num?)?.toInt();
      if (number != null) {
        map[number] = item;
      }
    }
    return map;
  }

  Map<int, String> _indexAyahs(List<dynamic>? rawAyahs) {
    if (rawAyahs == null) return const <int, String>{};
    final map = <int, String>{};
    for (final item in rawAyahs) {
      final ayahMap = item as Map<String, dynamic>;
      final number = (ayahMap['number'] as num?)?.toInt();
      final text = ayahMap['text'] as String?;
      if (number != null && text != null) {
        map[number] = text;
      }
    }
    return map;
  }
}

final quranRepositoryProvider = Provider<QuranRepository>(
  (ref) => QuranRepository(storage: ref.watch(preferencesStorageProvider)),
);
