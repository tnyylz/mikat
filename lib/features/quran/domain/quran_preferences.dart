import 'dart:convert';

/// Identifies a specific verse location inside the Quran reader.
class QuranReadingPosition {
  const QuranReadingPosition({
    required this.surahNumber,
    required this.ayahNumber,
  });

  factory QuranReadingPosition.fromJson(Map<String, dynamic> json) {
    return QuranReadingPosition(
      surahNumber: (json['surahNumber'] as num).toInt(),
      ayahNumber: (json['ayahNumber'] as num).toInt(),
    );
  }

  final int surahNumber;
  final int ayahNumber;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'surahNumber': surahNumber,
        'ayahNumber': ayahNumber,
      };

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        (other is QuranReadingPosition &&
            other.surahNumber == surahNumber &&
            other.ayahNumber == ayahNumber);
  }

  @override
  int get hashCode => Object.hash(surahNumber, ayahNumber);
}

/// Persisted reader preferences (font size, translation toggle, last read,
/// and bookmark).
class QuranReaderPreferences {
  const QuranReaderPreferences({
    this.arabicFontSize = defaultArabicFontSize,
    this.showTranslation = true,
    this.lastRead,
    this.bookmark,
  });

  static const double minArabicFontSize = 18.0;
  static const double maxArabicFontSize = 40.0;
  static const double defaultArabicFontSize = 26.0;

  final double arabicFontSize;
  final bool showTranslation;
  final QuranReadingPosition? lastRead;
  final QuranReadingPosition? bookmark;

  static QuranReaderPreferences tryParseJsonString(String? raw) {
    if (raw == null || raw.isEmpty) {
      return const QuranReaderPreferences();
    }
    try {
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final fontSize = ((map['arabicFontSize'] as num?)?.toDouble() ??
              defaultArabicFontSize)
          .clamp(minArabicFontSize, maxArabicFontSize);
      final showTranslation = (map['showTranslation'] as bool?) ?? true;
      final lastReadMap = map['lastRead'] as Map<String, dynamic>?;
      final bookmarkMap = map['bookmark'] as Map<String, dynamic>?;

      return QuranReaderPreferences(
        arabicFontSize: fontSize,
        showTranslation: showTranslation,
        lastRead: lastReadMap == null
            ? null
            : QuranReadingPosition.fromJson(lastReadMap),
        bookmark: bookmarkMap == null
            ? null
            : QuranReadingPosition.fromJson(bookmarkMap),
      );
    } on FormatException {
      return const QuranReaderPreferences();
    } on TypeError {
      return const QuranReaderPreferences();
    }
  }

  QuranReaderPreferences copyWith({
    double? arabicFontSize,
    bool? showTranslation,
    QuranReadingPosition? lastRead,
    bool clearLastRead = false,
    QuranReadingPosition? bookmark,
    bool clearBookmark = false,
  }) {
    return QuranReaderPreferences(
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      showTranslation: showTranslation ?? this.showTranslation,
      lastRead: clearLastRead ? null : (lastRead ?? this.lastRead),
      bookmark: clearBookmark ? null : (bookmark ?? this.bookmark),
    );
  }

  String toJsonString() {
    return jsonEncode(<String, dynamic>{
      'arabicFontSize': arabicFontSize,
      'showTranslation': showTranslation,
      'lastRead': lastRead?.toJson(),
      'bookmark': bookmark?.toJson(),
    });
  }
}
