/// Represents a single verse (ayah) with its verbatim Arabic text and
/// optional Turkish/English translations.
class QuranAyah {
  const QuranAyah({
    required this.surahNumber,
    required this.ayahNumber,
    required this.arabicText,
    this.turkishTranslation,
    this.englishTranslation,
  });

  final int surahNumber;
  final int ayahNumber;
  final String arabicText;
  final String? turkishTranslation;
  final String? englishTranslation;

  String? translationForLocale(String languageCode) {
    if (languageCode == 'tr') {
      return turkishTranslation;
    }
    return englishTranslation;
  }
}

/// Summary metadata for a surah shown in the surah list.
class QuranSurahSummary {
  const QuranSurahSummary({
    required this.number,
    required this.nameArabic,
    required this.nameTr,
    required this.nameEn,
    required this.ayahCount,
  });

  final int number;
  final String nameArabic;
  final String nameTr;
  final String nameEn;
  final int ayahCount;

  String localizedName(String languageCode) {
    return languageCode == 'tr' ? nameTr : nameEn;
  }
}

/// Full surah payload containing metadata and ordered verses.
class QuranSurah {
  const QuranSurah({
    required this.summary,
    required this.ayahs,
  });

  final QuranSurahSummary summary;
  final List<QuranAyah> ayahs;
}
