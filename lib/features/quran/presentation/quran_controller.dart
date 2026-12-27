import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:mikat/features/quran/data/quran_repository.dart';
import 'package:mikat/features/quran/domain/quran_models.dart';
import 'package:mikat/features/quran/domain/quran_preferences.dart';

final quranSummariesProvider = FutureProvider<List<QuranSurahSummary>>(
  (ref) => ref.watch(quranRepositoryProvider).loadSurahSummaries(),
);

final quranSurahProvider = FutureProvider.family<QuranSurah?, int>(
  (ref, surahNumber) => ref.watch(quranRepositoryProvider).loadSurah(surahNumber),
);

/// Manages persisted Quran reader preferences (font size, translation toggle,
/// last read position, and bookmark).
class QuranReaderPreferencesController extends Notifier<QuranReaderPreferences> {
  @override
  QuranReaderPreferences build() {
    return ref.watch(quranRepositoryProvider).loadPreferences();
  }

  Future<void> increaseFontSize() async {
    final next = (state.arabicFontSize + 2.0).clamp(
      QuranReaderPreferences.minArabicFontSize,
      QuranReaderPreferences.maxArabicFontSize,
    );
    await _update(state.copyWith(arabicFontSize: next));
  }

  Future<void> decreaseFontSize() async {
    final next = (state.arabicFontSize - 2.0).clamp(
      QuranReaderPreferences.minArabicFontSize,
      QuranReaderPreferences.maxArabicFontSize,
    );
    await _update(state.copyWith(arabicFontSize: next));
  }

  Future<void> toggleTranslation() async {
    await _update(state.copyWith(showTranslation: !state.showTranslation));
  }

  Future<void> saveLastRead(int surahNumber, int ayahNumber) async {
    final nextBySurah = Map<int, int>.from(state.lastReadBySurah)
      ..[surahNumber] = ayahNumber;
    await _update(
      state.copyWith(
        lastRead: QuranReadingPosition(
          surahNumber: surahNumber,
          ayahNumber: ayahNumber,
        ),
        lastReadBySurah: Map<int, int>.unmodifiable(nextBySurah),
      ),
    );
  }

  Future<void> toggleBookmark(int surahNumber, int ayahNumber) async {
    final target = QuranReadingPosition(
      surahNumber: surahNumber,
      ayahNumber: ayahNumber,
    );
    final nextBookmarks = List<QuranReadingPosition>.from(state.bookmarks);
    if (nextBookmarks.contains(target)) {
      nextBookmarks.remove(target);
    } else {
      nextBookmarks.add(target);
    }
    await _update(
      state.copyWith(
        bookmarks: List<QuranReadingPosition>.unmodifiable(nextBookmarks),
      ),
    );
  }

  Future<void> _update(QuranReaderPreferences next) async {
    state = next;
    await ref.read(quranRepositoryProvider).savePreferences(next);
  }
}

final quranReaderPreferencesProvider =
    NotifierProvider<QuranReaderPreferencesController, QuranReaderPreferences>(
  QuranReaderPreferencesController.new,
);
