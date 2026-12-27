/// Curated daily verse entry loaded from `assets/data/daily_ayahs.json`.
class DailyAyah {
  const DailyAyah({
    required this.surahNumber,
    required this.ayahNumber,
    required this.surahNameTr,
    required this.surahNameEn,
    required this.arabicText,
    required this.translationTr,
    required this.translationEn,
    required this.sourceTr,
    required this.sourceEn,
  });

  factory DailyAyah.fromJson(Map<String, dynamic> json) {
    return DailyAyah(
      surahNumber: (json['surahNumber'] as num).toInt(),
      ayahNumber: (json['ayahNumber'] as num).toInt(),
      surahNameTr: json['surahNameTr'] as String,
      surahNameEn: json['surahNameEn'] as String,
      arabicText: json['arabicText'] as String,
      translationTr: json['translationTr'] as String,
      translationEn: json['translationEn'] as String,
      sourceTr: json['sourceTr'] as String,
      sourceEn: json['sourceEn'] as String,
    );
  }

  final int surahNumber;
  final int ayahNumber;
  final String surahNameTr;
  final String surahNameEn;
  final String arabicText;
  final String translationTr;
  final String translationEn;
  final String sourceTr;
  final String sourceEn;

  String surahNameForLocale(String languageCode) =>
      languageCode == 'tr' ? surahNameTr : surahNameEn;

  String translationForLocale(String languageCode) =>
      languageCode == 'tr' ? translationTr : translationEn;

  String sourceForLocale(String languageCode) =>
      languageCode == 'tr' ? sourceTr : sourceEn;
}

/// Deterministically selects the ayah for [localDate] in order.
/// Returns `null` when [ayahs] is empty.
DailyAyah? selectDailyAyah(List<DailyAyah> ayahs, DateTime localDate) {
  if (ayahs.isEmpty) return null;

  final epochDay = DateTime.utc(
    localDate.year,
    localDate.month,
    localDate.day,
  ).difference(DateTime.utc(2026, 1, 1)).inDays;

  final index = ((epochDay % ayahs.length) + ayahs.length) % ayahs.length;
  return ayahs[index];
}
