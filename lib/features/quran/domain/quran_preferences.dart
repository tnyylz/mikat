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

/// Persisted reader preferences (font size, translation toggle, per-surah
/// last read positions, and multiple bookmarks).
class QuranReaderPreferences {
  const QuranReaderPreferences({
    this.arabicFontSize = defaultArabicFontSize,
    this.showTranslation = true,
    this.lastRead,
    this.lastReadBySurah = const <int, int>{},
    this.bookmarks = const <QuranReadingPosition>[],
  });

  static const double minArabicFontSize = 18.0;
  static const double maxArabicFontSize = 40.0;
  static const double defaultArabicFontSize = 26.0;

  final double arabicFontSize;
  final bool showTranslation;
  final QuranReadingPosition? lastRead;
  final Map<int, int> lastReadBySurah;
  final List<QuranReadingPosition> bookmarks;

  /// Backwards-compatible accessor returning the latest bookmark if any.
  QuranReadingPosition? get bookmark =>
      bookmarks.isEmpty ? null : bookmarks.last;

  bool isBookmarked(int surahNumber, int ayahNumber) {
    return bookmarks.contains(
      QuranReadingPosition(surahNumber: surahNumber, ayahNumber: ayahNumber),
    );
  }

  int? lastReadAyahForSurah(int surahNumber) {
    return lastReadBySurah[surahNumber] ??
        (lastRead?.surahNumber == surahNumber ? lastRead!.ayahNumber : null);
  }

  QuranReadingPosition? firstBookmarkForSurah(int surahNumber) {
    for (final item in bookmarks) {
      if (item.surahNumber == surahNumber) return item;
    }
    return null;
  }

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
      final lastRead = lastReadMap == null
          ? null
          : QuranReadingPosition.fromJson(lastReadMap);

      final lastReadBySurah = <int, int>{};
      final rawBySurah = map['lastReadBySurah'] as Map<String, dynamic>?;
      if (rawBySurah != null) {
        for (final entry in rawBySurah.entries) {
          final surahNum = int.tryParse(entry.key);
          final ayahNum = (entry.value as num?)?.toInt();
          if (surahNum != null && ayahNum != null) {
            lastReadBySurah[surahNum] = ayahNum;
          }
        }
      } else if (lastRead != null) {
        lastReadBySurah[lastRead.surahNumber] = lastRead.ayahNumber;
      }

      final bookmarks = <QuranReadingPosition>[];
      final rawBookmarks = map['bookmarks'] as List<dynamic>?;
      if (rawBookmarks != null) {
        for (final item in rawBookmarks) {
          bookmarks.add(
            QuranReadingPosition.fromJson(item as Map<String, dynamic>),
          );
        }
      } else {
        final legacyBookmarkMap = map['bookmark'] as Map<String, dynamic>?;
        if (legacyBookmarkMap != null) {
          bookmarks.add(QuranReadingPosition.fromJson(legacyBookmarkMap));
        }
      }

      return QuranReaderPreferences(
        arabicFontSize: fontSize,
        showTranslation: showTranslation,
        lastRead: lastRead,
        lastReadBySurah: Map<int, int>.unmodifiable(lastReadBySurah),
        bookmarks: List<QuranReadingPosition>.unmodifiable(bookmarks),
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
    Map<int, int>? lastReadBySurah,
    List<QuranReadingPosition>? bookmarks,
  }) {
    return QuranReaderPreferences(
      arabicFontSize: arabicFontSize ?? this.arabicFontSize,
      showTranslation: showTranslation ?? this.showTranslation,
      lastRead: clearLastRead ? null : (lastRead ?? this.lastRead),
      lastReadBySurah: lastReadBySurah ?? this.lastReadBySurah,
      bookmarks: bookmarks ?? this.bookmarks,
    );
  }

  String toJsonString() {
    return jsonEncode(<String, dynamic>{
      'arabicFontSize': arabicFontSize,
      'showTranslation': showTranslation,
      'lastRead': lastRead?.toJson(),
      'lastReadBySurah': <String, int>{
        for (final entry in lastReadBySurah.entries)
          entry.key.toString(): entry.value,
      },
      'bookmarks': bookmarks.map((b) => b.toJson()).toList(growable: false),
    });
  }
}
