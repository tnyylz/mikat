/// Represents a verified religious day entry from `assets/data/holy_days.json`.
class HolyDay {
  const HolyDay({
    required this.dateIso,
    required this.titleTr,
    required this.titleEn,
    required this.source,
  });

  factory HolyDay.fromJson(Map<String, dynamic> json) {
    return HolyDay(
      dateIso: json['date'] as String,
      titleTr: json['titleTr'] as String,
      titleEn: json['titleEn'] as String,
      source: (json['source'] as String?) ?? '',
    );
  }

  final String dateIso;
  final String titleTr;
  final String titleEn;
  final String source;

  DateTime? get parsedDate => DateTime.tryParse(dateIso);

  String localizedTitle(String languageCode) =>
      languageCode == 'tr' ? titleTr : titleEn;
}
