/// Travel supplication entry from `assets/data/duas.json`.
class TravelDua {
  const TravelDua({
    required this.titleTr,
    required this.titleEn,
    required this.arabicText,
    required this.transliteration,
    required this.meaningTr,
    required this.meaningEn,
    required this.source,
  });

  factory TravelDua.fromJson(Map<String, dynamic> json) {
    return TravelDua(
      titleTr: json['titleTr'] as String,
      titleEn: json['titleEn'] as String,
      arabicText: json['arabicText'] as String,
      transliteration: (json['transliteration'] as String?) ?? '',
      meaningTr: json['meaningTr'] as String,
      meaningEn: json['meaningEn'] as String,
      source: (json['source'] as String?) ?? '',
    );
  }

  final String titleTr;
  final String titleEn;
  final String arabicText;
  final String transliteration;
  final String meaningTr;
  final String meaningEn;
  final String source;

  String localizedTitle(String languageCode) =>
      languageCode == 'tr' ? titleTr : titleEn;

  String localizedMeaning(String languageCode) =>
      languageCode == 'tr' ? meaningTr : meaningEn;
}

/// Verified seferilik fiqh note with madhab differences and source attribution.
class SeferilikNote {
  const SeferilikNote({
    required this.titleTr,
    required this.titleEn,
    required this.bodyTr,
    required this.bodyEn,
    required this.madhabDifferencesTr,
    required this.madhabDifferencesEn,
    required this.source,
  });

  factory SeferilikNote.fromJson(Map<String, dynamic> json) {
    return SeferilikNote(
      titleTr: json['titleTr'] as String,
      titleEn: json['titleEn'] as String,
      bodyTr: json['bodyTr'] as String,
      bodyEn: json['bodyEn'] as String,
      madhabDifferencesTr: (json['madhabDifferencesTr'] as String?) ?? '',
      madhabDifferencesEn: (json['madhabDifferencesEn'] as String?) ?? '',
      source: (json['source'] as String?) ?? '',
    );
  }

  final String titleTr;
  final String titleEn;
  final String bodyTr;
  final String bodyEn;
  final String madhabDifferencesTr;
  final String madhabDifferencesEn;
  final String source;

  String localizedTitle(String languageCode) =>
      languageCode == 'tr' ? titleTr : titleEn;

  String localizedBody(String languageCode) =>
      languageCode == 'tr' ? bodyTr : bodyEn;

  String localizedMadhabDifferences(String languageCode) =>
      languageCode == 'tr' ? madhabDifferencesTr : madhabDifferencesEn;
}

class TravelContent {
  const TravelContent({
    required this.duas,
    required this.seferilikNotes,
  });

  final List<TravelDua> duas;
  final List<SeferilikNote> seferilikNotes;

  bool get isEmpty => duas.isEmpty && seferilikNotes.isEmpty;
}
