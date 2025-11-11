// models/surah_model.dart
import 'package:flutter/material.dart';

/// Represents a Surah (Chapter) from the Quran
class SurahInfo {
  final int number;
  final String arabicName;
  final String englishName;
  final int verseCount;
  final String placeOfRevelation;
  final int juzNumber;

  const SurahInfo({
    required this.number,
    required this.arabicName,
    required this.englishName,
    required this.verseCount,
    required this.placeOfRevelation,
    required this.juzNumber,
  });

  /// Get place of revelation in Arabic
  String get placeInArabic {
    return placeOfRevelation == 'Makkah' ? 'مكية' : 'مدنية';
  }

  /// Get color based on place of revelation
  Color get placeColor {
    return placeOfRevelation == 'Makkah' 
        ? const Color(0xFFFF6B35) // Orange for Makkah
        : const Color(0xFF4CAF50); // Green for Madinah
  }

  /// Create a copy with modified properties
  SurahInfo copyWith({
    int? number,
    String? arabicName,
    String? englishName,
    int? verseCount,
    String? placeOfRevelation,
    int? juzNumber,
  }) {
    return SurahInfo(
      number: number ?? this.number,
      arabicName: arabicName ?? this.arabicName,
      englishName: englishName ?? this.englishName,
      verseCount: verseCount ?? this.verseCount,
      placeOfRevelation: placeOfRevelation ?? this.placeOfRevelation,
      juzNumber: juzNumber ?? this.juzNumber,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'arabicName': arabicName,
      'englishName': englishName,
      'verseCount': verseCount,
      'placeOfRevelation': placeOfRevelation,
      'juzNumber': juzNumber,
    };
  }

  /// Create from JSON
  factory SurahInfo.fromJson(Map<String, dynamic> json) {
    return SurahInfo(
      number: json['number'] as int,
      arabicName: json['arabicName'] as String,
      englishName: json['englishName'] as String,
      verseCount: json['verseCount'] as int,
      placeOfRevelation: json['placeOfRevelation'] as String,
      juzNumber: json['juzNumber'] as int,
    );
  }

  @override
  String toString() {
    return 'SurahInfo(number: $number, arabicName: $arabicName, englishName: $englishName, verseCount: $verseCount, placeOfRevelation: $placeOfRevelation, juzNumber: $juzNumber)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SurahInfo &&
        other.number == number &&
        other.arabicName == arabicName &&
        other.englishName == englishName &&
        other.verseCount == verseCount &&
        other.placeOfRevelation == placeOfRevelation &&
        other.juzNumber == juzNumber;
  }

  @override
  int get hashCode {
    return Object.hash(
      number,
      arabicName,
      englishName,
      verseCount,
      placeOfRevelation,
      juzNumber,
    );
  }
}

/// Represents a verse from the Quran
class VerseInfo {
  final int surahNumber;
  final int verseNumber;
  final String arabicText;
  final String? translation;
  final bool isSajdahVerse;
  final String? transliteration;
  final List<String>? tags;

  const VerseInfo({
    required this.surahNumber,
    required this.verseNumber,
    required this.arabicText,
    this.translation,
    this.isSajdahVerse = false,
    this.transliteration,
    this.tags,
  });

  /// Get verse reference (Surah:Verse)
  String get reference => '$surahNumber:$verseNumber';

  /// Get formatted verse number in Arabic
  String get formattedNumber => '﴿$verseNumber﴾';

  /// Check if verse has translation
  bool get hasTranslation => translation != null && translation!.isNotEmpty;

  /// Check if verse has transliteration
  bool get hasTransliteration => transliteration != null && transliteration!.isNotEmpty;

  /// Create a copy with modified properties
  VerseInfo copyWith({
    int? surahNumber,
    int? verseNumber,
    String? arabicText,
    String? translation,
    bool? isSajdahVerse,
    String? transliteration,
    List<String>? tags,
  }) {
    return VerseInfo(
      surahNumber: surahNumber ?? this.surahNumber,
      verseNumber: verseNumber ?? this.verseNumber,
      arabicText: arabicText ?? this.arabicText,
      translation: translation ?? this.translation,
      isSajdahVerse: isSajdahVerse ?? this.isSajdahVerse,
      transliteration: transliteration ?? this.transliteration,
      tags: tags ?? this.tags,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'surahNumber': surahNumber,
      'verseNumber': verseNumber,
      'arabicText': arabicText,
      'translation': translation,
      'isSajdahVerse': isSajdahVerse,
      'transliteration': transliteration,
      'tags': tags,
    };
  }

  /// Create from JSON
  factory VerseInfo.fromJson(Map<String, dynamic> json) {
    return VerseInfo(
      surahNumber: json['surahNumber'] as int,
      verseNumber: json['verseNumber'] as int,
      arabicText: json['arabicText'] as String,
      translation: json['translation'] as String?,
      isSajdahVerse: json['isSajdahVerse'] as bool? ?? false,
      transliteration: json['transliteration'] as String?,
      tags: json['tags'] != null 
          ? List<String>.from(json['tags'] as List)
          : null,
    );
  }

  @override
  String toString() {
    return 'VerseInfo(surahNumber: $surahNumber, verseNumber: $verseNumber, arabicText: $arabicText, translation: $translation, isSajdahVerse: $isSajdahVerse)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is VerseInfo &&
        other.surahNumber == surahNumber &&
        other.verseNumber == verseNumber &&
        other.arabicText == arabicText &&
        other.translation == translation &&
        other.isSajdahVerse == isSajdahVerse &&
        other.transliteration == transliteration;
  }

  @override
  int get hashCode {
    return Object.hash(
      surahNumber,
      verseNumber,
      arabicText,
      translation,
      isSajdahVerse,
      transliteration,
    );
  }
}

/// Enumeration for reading modes
enum ReadingMode {
  continuous,
  mushafPages,
}

/// Extension for ReadingMode
extension ReadingModeExtension on ReadingMode {
  String get displayName {
    switch (this) {
      case ReadingMode.continuous:
        return 'القراءة المتواصلة';
      case ReadingMode.mushafPages:
        return 'صفحات المصحف';
    }
  }

  String get description {
    switch (this) {
      case ReadingMode.continuous:
        return 'قراءة متواصلة للسورة بصفحات منتظمة';
      case ReadingMode.mushafPages:
        return 'توزيع الآيات كما في المصحف الشريف';
    }
  }
}

/// Reading preferences for the Quran reader
class ReadingPreferences {
  final double fontSize;
  final ReadingMode readingMode;
  final bool showTranslation;
  final bool showTransliteration;
  final String fontFamily;
  final Color backgroundColor;
  final Color textColor;
  final double lineHeight;
  final bool nightMode;

  const ReadingPreferences({
    this.fontSize = 20.0,
    this.readingMode = ReadingMode.continuous,
    this.showTranslation = false,
    this.showTransliteration = false,
    this.fontFamily = 'Amiri Quran',
    this.backgroundColor = const Color(0xFFF5F5DC),
    this.textColor = const Color(0xFF8B4513),
    this.lineHeight = 1.8,
    this.nightMode = false,
  });

  /// Create a copy with modified properties
  ReadingPreferences copyWith({
    double? fontSize,
    ReadingMode? readingMode,
    bool? showTranslation,
    bool? showTransliteration,
    String? fontFamily,
    Color? backgroundColor,
    Color? textColor,
    double? lineHeight,
    bool? nightMode,
  }) {
    return ReadingPreferences(
      fontSize: fontSize ?? this.fontSize,
      readingMode: readingMode ?? this.readingMode,
      showTranslation: showTranslation ?? this.showTranslation,
      showTransliteration: showTransliteration ?? this.showTransliteration,
      fontFamily: fontFamily ?? this.fontFamily,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      textColor: textColor ?? this.textColor,
      lineHeight: lineHeight ?? this.lineHeight,
      nightMode: nightMode ?? this.nightMode,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'fontSize': fontSize,
      'readingMode': readingMode.name,
      'showTranslation': showTranslation,
      'showTransliteration': showTransliteration,
      'fontFamily': fontFamily,
      'backgroundColor': backgroundColor.value,
      'textColor': textColor.value,
      'lineHeight': lineHeight,
      'nightMode': nightMode,
    };
  }

  /// Create from JSON
  factory ReadingPreferences.fromJson(Map<String, dynamic> json) {
    return ReadingPreferences(
      fontSize: json['fontSize'] as double? ?? 20.0,
      readingMode: ReadingMode.values.firstWhere(
        (mode) => mode.name == json['readingMode'],
        orElse: () => ReadingMode.continuous,
      ),
      showTranslation: json['showTranslation'] as bool? ?? false,
      showTransliteration: json['showTransliteration'] as bool? ?? false,
      fontFamily: json['fontFamily'] as String? ?? 'Amiri Quran',
      backgroundColor: Color(json['backgroundColor'] as int? ?? 0xFFF5F5DC),
      textColor: Color(json['textColor'] as int? ?? 0xFF8B4513),
      lineHeight: json['lineHeight'] as double? ?? 1.8,
      nightMode: json['nightMode'] as bool? ?? false,
    );
  }

  @override
  String toString() {
    return 'ReadingPreferences(fontSize: $fontSize, readingMode: $readingMode, showTranslation: $showTranslation, showTransliteration: $showTransliteration, fontFamily: $fontFamily, nightMode: $nightMode)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReadingPreferences &&
        other.fontSize == fontSize &&
        other.readingMode == readingMode &&
        other.showTranslation == showTranslation &&
        other.showTransliteration == showTransliteration &&
        other.fontFamily == fontFamily &&
        other.backgroundColor == backgroundColor &&
        other.textColor == textColor &&
        other.lineHeight == lineHeight &&
        other.nightMode == nightMode;
  }

  @override
  int get hashCode {
    return Object.hash(
      fontSize,
      readingMode,
      showTranslation,
      showTransliteration,
      fontFamily,
      backgroundColor,
      textColor,
      lineHeight,
      nightMode,
    );
  }
}

/// Juz (Part) information
class JuzInfo {
  final int number;
  final String arabicName;
  final String englishName;
  final int startSurah;
  final int startVerse;
  final int endSurah;
  final int endVerse;
  final int startPage;
  final int endPage;

  const JuzInfo({
    required this.number,
    required this.arabicName,
    required this.englishName,
    required this.startSurah,
    required this.startVerse,
    required this.endSurah,
    required this.endVerse,
    required this.startPage,
    required this.endPage,
  });

  /// Get display name for the Juz
  String get displayName => 'الجزء $arabicName';

  /// Get range description
  String get rangeDescription => 'من سورة $startSurah إلى سورة $endSurah';

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'number': number,
      'arabicName': arabicName,
      'englishName': englishName,
      'startSurah': startSurah,
      'startVerse': startVerse,
      'endSurah': endSurah,
      'endVerse': endVerse,
      'startPage': startPage,
      'endPage': endPage,
    };
  }

  /// Create from JSON
  factory JuzInfo.fromJson(Map<String, dynamic> json) {
    return JuzInfo(
      number: json['number'] as int,
      arabicName: json['arabicName'] as String,
      englishName: json['englishName'] as String,
      startSurah: json['startSurah'] as int,
      startVerse: json['startVerse'] as int,
      endSurah: json['endSurah'] as int,
      endVerse: json['endVerse'] as int,
      startPage: json['startPage'] as int,
      endPage: json['endPage'] as int,
    );
  }

  @override
  String toString() {
    return 'JuzInfo(number: $number, arabicName: $arabicName, startSurah: $startSurah, endSurah: $endSurah)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is JuzInfo &&
        other.number == number &&
        other.arabicName == arabicName &&
        other.englishName == englishName &&
        other.startSurah == startSurah &&
        other.startVerse == startVerse &&
        other.endSurah == endSurah &&
        other.endVerse == endVerse &&
        other.startPage == startPage &&
        other.endPage == endPage;
  }

  @override
  int get hashCode {
    return Object.hash(
      number,
      arabicName,
      englishName,
      startSurah,
      startVerse,
      endSurah,
      endVerse,
      startPage,
      endPage,
    );
  }
}

/// Reading progress tracking
class ReadingProgress {
  final int currentSurah;
  final int currentVerse;
  final int? currentPage;
  final DateTime lastReadTime;
  final Duration totalReadingTime;
  final Map<int, bool> completedSurahs;
  final int streak; // Reading streak in days

  const ReadingProgress({
    required this.currentSurah,
    required this.currentVerse,
    this.currentPage,
    required this.lastReadTime,
    this.totalReadingTime = Duration.zero,
    this.completedSurahs = const {},
    this.streak = 0,
  });

  /// Calculate reading progress percentage
  double get overallProgress {
    // This is a simplified calculation
    // In a real app, you'd calculate based on total verses/pages
    final completedCount = completedSurahs.values.where((completed) => completed).length;
    return (completedCount / 114) * 100; // 114 total surahs
  }

  /// Check if a surah is completed
  bool isSurahCompleted(int surahNumber) {
    return completedSurahs[surahNumber] ?? false;
  }

  /// Create a copy with modified properties
  ReadingProgress copyWith({
    int? currentSurah,
    int? currentVerse,
    int? currentPage,
    DateTime? lastReadTime,
    Duration? totalReadingTime,
    Map<int, bool>? completedSurahs,
    int? streak,
  }) {
    return ReadingProgress(
      currentSurah: currentSurah ?? this.currentSurah,
      currentVerse: currentVerse ?? this.currentVerse,
      currentPage: currentPage ?? this.currentPage,
      lastReadTime: lastReadTime ?? this.lastReadTime,
      totalReadingTime: totalReadingTime ?? this.totalReadingTime,
      completedSurahs: completedSurahs ?? this.completedSurahs,
      streak: streak ?? this.streak,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'currentSurah': currentSurah,
      'currentVerse': currentVerse,
      'currentPage': currentPage,
      'lastReadTime': lastReadTime.toIso8601String(),
      'totalReadingTime': totalReadingTime.inMilliseconds,
      'completedSurahs': completedSurahs.map(
        (key, value) => MapEntry(key.toString(), value),
      ),
      'streak': streak,
    };
  }

  /// Create from JSON
  factory ReadingProgress.fromJson(Map<String, dynamic> json) {
    return ReadingProgress(
      currentSurah: json['currentSurah'] as int,
      currentVerse: json['currentVerse'] as int,
      currentPage: json['currentPage'] as int?,
      lastReadTime: DateTime.parse(json['lastReadTime'] as String),
      totalReadingTime: Duration(milliseconds: json['totalReadingTime'] as int? ?? 0),
      completedSurahs: Map<int, bool>.from(
        (json['completedSurahs'] as Map<String, dynamic>? ?? {}).map(
          (key, value) => MapEntry(int.parse(key), value as bool),
        ),
      ),
      streak: json['streak'] as int? ?? 0,
    );
  }

  @override
  String toString() {
    return 'ReadingProgress(currentSurah: $currentSurah, currentVerse: $currentVerse, overallProgress: ${overallProgress.toStringAsFixed(1)}%, streak: $streak days)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is ReadingProgress &&
        other.currentSurah == currentSurah &&
        other.currentVerse == currentVerse &&
        other.currentPage == currentPage &&
        other.lastReadTime == lastReadTime &&
        other.totalReadingTime == totalReadingTime &&
        other.streak == streak;
  }

  @override
  int get hashCode {
    return Object.hash(
      currentSurah,
      currentVerse,
      currentPage,
      lastReadTime,
      totalReadingTime,
      streak,
    );
  }
}