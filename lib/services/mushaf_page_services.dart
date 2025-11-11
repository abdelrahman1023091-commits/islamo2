// services/mushaf_page_services.dart
import 'package:quran/quran.dart' as quran;
import 'package:daleel_elmouslim/models/surah_model.dart';

/// Enhanced service for handling Mushaf page distribution and bookmarks
class MushafService {
  static const int totalPages = 604; // Total pages in Mushaf

  /// Get the Mushaf page number for a specific verse
  static int getPageNumberForVerse(int surahNumber, int verseNumber) {
    try {
      return quran.getPageNumber(surahNumber, verseNumber);
    } catch (e) {
      // Fallback calculation if the package method fails
      return _calculatePageNumber(surahNumber, verseNumber);
    }
  }

  /// Fallback method to calculate page number
  static int _calculatePageNumber(int surahNumber, int verseNumber) {
    // This is a simplified calculation
    // In a real implementation, you'd have the exact page mappings
    int estimatedPage = 1;
    
    for (int s = 1; s < surahNumber; s++) {
      final verses = quran.getVerseCount(s);
      estimatedPage += (verses / 15).ceil(); // Rough estimate
    }
    
    estimatedPage += (verseNumber / 15).ceil();
    return estimatedPage.clamp(1, totalPages);
  }

  /// Get all verses for a specific Mushaf page with enhanced data structure
  static Future<MushafPageData> getEnhancedMushafPage(int pageNumber) async {
    if (pageNumber < 1 || pageNumber > totalPages) {
      throw ArgumentError('Invalid page number: $pageNumber');
    }

    try {
      // Use Quran package to get page verses
      final pageData = quran.getPageData(pageNumber);
      
      // Group verses by surah
      Map<int, List<VerseInfo>> surahGroups = {};
      int juzNumber = 1;
      
      for (final verseData in pageData) {
        final surahNum = verseData['surah'] as int;
        final verseNum = verseData['verse'] as int;
        
        // Get Juz number from first verse
        if (surahGroups.isEmpty) {
          juzNumber = quran.getJuzNumber(surahNum, verseNum);
        }
        
        if (!surahGroups.containsKey(surahNum)) {
          surahGroups[surahNum] = [];
        }
        
        final verseText = quran.getVerse(surahNum, verseNum, verseEndSymbol: false);
        
        surahGroups[surahNum]!.add(VerseInfo(
          surahNumber: surahNum,
          verseNumber: verseNum,
          arabicText: verseText,
          translation: null,
          isSajdahVerse: quran.isSajdahVerse(surahNum, verseNum),
        ));
      }

      return MushafPageData(
        pageNumber: pageNumber,
        surahGroups: surahGroups,
        juzNumber: juzNumber,
      );
    } catch (e) {
      // Return empty page data if there's an error
      return MushafPageData(
        pageNumber: pageNumber,
        surahGroups: {},
        juzNumber: 1,
      );
    }
  }

  /// Get page range for a complete surah in continuous mode
  static Future<List<List<VerseInfo>>> getSurahPages(
    int surahNumber, 
    int versesPerPage,
  ) async {
    final pages = <List<VerseInfo>>[];
    final verses = <VerseInfo>[];

    try {
      final verseCount = quran.getVerseCount(surahNumber);

      // Load all verses
      for (int i = 1; i <= verseCount; i++) {
        try {
          final arabicText = quran.getVerse(surahNumber, i, verseEndSymbol: false);
          verses.add(VerseInfo(
            surahNumber: surahNumber,
            verseNumber: i,
            arabicText: arabicText,
            translation: null,
            isSajdahVerse: quran.isSajdahVerse(surahNumber, i),
          ));
        } catch (e) {
          // Skip problematic verses but continue loading others
          print('Error loading verse $surahNumber:$i - $e');
        }
      }

      // Split into pages
      if (verses.length <= versesPerPage) {
        pages.add(verses);
      } else {
        for (int i = 0; i < verses.length; i += versesPerPage) {
          final end = (i + versesPerPage < verses.length) ? 
              i + versesPerPage : verses.length;
          pages.add(verses.sublist(i, end));
        }
      }
    } catch (e) {
      print('Error loading surah $surahNumber: $e');
      // Return at least one empty page to avoid crashes
      pages.add([]);
    }

    return pages;
  }

  /// Get the next surah number
  static int? getNextSurah(int currentSurah) {
    if (currentSurah < quran.totalSurahCount) {
      return currentSurah + 1;
    }
    return null; // End of Quran
  }

  /// Get the previous surah number
  static int? getPreviousSurah(int currentSurah) {
    if (currentSurah > 1) {
      return currentSurah - 1;
    }
    return null; // Beginning of Quran
  }

  /// Calculate continuous reading pages across multiple surahs
  static Future<List<List<VerseInfo>>> getContinuousPages(
    int startSurah,
    int startVerse,
    int versesPerPage,
  ) async {
    final pages = <List<VerseInfo>>[];
    List<VerseInfo> currentPage = [];
    
    int currentSurah = startSurah;
    int currentVerse = startVerse;

    try {
      while (currentSurah <= quran.totalSurahCount) {
        final verseCount = quran.getVerseCount(currentSurah);
        
        for (int verse = currentVerse; verse <= verseCount; verse++) {
          if (currentPage.length >= versesPerPage) {
            pages.add(List.from(currentPage));
            currentPage.clear();
          }

          try {
            final arabicText = quran.getVerse(currentSurah, verse, verseEndSymbol: false);
            currentPage.add(VerseInfo(
              surahNumber: currentSurah,
              verseNumber: verse,
              arabicText: arabicText,
              translation: null,
              isSajdahVerse: quran.isSajdahVerse(currentSurah, verse),
            ));
          } catch (e) {
            // Skip problematic verses
            print('Error loading verse $currentSurah:$verse - $e');
          }
        }

        currentSurah++;
        currentVerse = 1; // Reset verse counter for next surah
      }

      // Add remaining verses if any
      if (currentPage.isNotEmpty) {
        pages.add(currentPage);
      }
    } catch (e) {
      print('Error in continuous reading: $e');
      // Ensure we have at least one page
      if (pages.isEmpty && currentPage.isEmpty) {
        pages.add([]);
      } else if (currentPage.isNotEmpty) {
        pages.add(currentPage);
      }
    }

    return pages;
  }

  /// Get all pages for a specific Juz
  static Future<List<MushafPageData>> getJuzPages(int juzNumber) async {
    final pages = <MushafPageData>[];
    
    try {
      // Get the page range for this Juz
      final startPage = _getJuzStartPage(juzNumber);
      final endPage = _getJuzEndPage(juzNumber);
      
      for (int page = startPage; page <= endPage; page++) {
        final pageData = await getEnhancedMushafPage(page);
        if (pageData.surahGroups.isNotEmpty) {
          pages.add(pageData);
        }
      }
    } catch (e) {
      print('Error loading Juz $juzNumber: $e');
    }
    
    return pages;
  }

  /// Get starting page for a Juz (approximate)
  static int _getJuzStartPage(int juzNumber) {
    // This is a rough approximation - in a real app you'd have exact mappings
    return ((juzNumber - 1) * 20) + 1;
  }

  /// Get ending page for a Juz (approximate)
  static int _getJuzEndPage(int juzNumber) {
    return (juzNumber * 20).clamp(1, totalPages);
  }

  /// Search for verses containing specific text
  static Future<List<SearchResult>> searchInQuran(String query) async {
    final results = <SearchResult>[];
    
    if (query.trim().isEmpty) return results;
    
    try {
      for (int surah = 1; surah <= quran.totalSurahCount; surah++) {
        final verseCount = quran.getVerseCount(surah);
        
        for (int verse = 1; verse <= verseCount; verse++) {
          try {
            final verseText = quran.getVerse(surah, verse, verseEndSymbol: false);
            
            if (verseText.contains(query)) {
              final pageNumber = getPageNumberForVerse(surah, verse);
              
              results.add(SearchResult(
                surahNumber: surah,
                verseNumber: verse,
                verseText: verseText,
                pageNumber: pageNumber,
                surahName: quran.getSurahNameArabic(surah),
              ));
            }
          } catch (e) {
            // Skip problematic verses
            continue;
          }
        }
      }
    } catch (e) {
      print('Error in search: $e');
    }
    
    return results;
  }
}

/// Enhanced data class for Mushaf pages
class MushafPageData {
  final int pageNumber;
  final Map<int, List<VerseInfo>> surahGroups; // surahNumber -> List of verses
  final int juzNumber;

  MushafPageData({
    required this.pageNumber,
    required this.surahGroups,
    required this.juzNumber,
  });

  /// Get all verses in this page
  List<VerseInfo> get allVerses {
    final verses = <VerseInfo>[];
    for (final surahVerses in surahGroups.values) {
      verses.addAll(surahVerses);
    }
    return verses;
  }

  /// Check if this page contains verses from multiple surahs
  bool get hasMultipleSurahs => surahGroups.length > 1;

  /// Get the primary surah for this page (the one with most verses)
  int get primarySurah {
    if (surahGroups.isEmpty) return 1;
    
    int maxVerses = 0;
    int primarySurahNumber = surahGroups.keys.first;
    
    for (final entry in surahGroups.entries) {
      if (entry.value.length > maxVerses) {
        maxVerses = entry.value.length;
        primarySurahNumber = entry.key;
      }
    }
    
    return primarySurahNumber;
  }
}

/// Search result model
class SearchResult {
  final int surahNumber;
  final int verseNumber;
  final String verseText;
  final int pageNumber;
  final String surahName;

  SearchResult({
    required this.surahNumber,
    required this.verseNumber,
    required this.verseText,
    required this.pageNumber,
    required this.surahName,
  });
}

/// Enhanced service for managing bookmarks with better persistence simulation
class BookmarkService {
  static const String _bookmarkKey = 'quran_bookmarks';
  static const String _lastPositionKey = 'last_reading_position';

  // Simulate persistent storage with static variables
  static final List<Bookmark> _bookmarks = [];
  static Bookmark? _lastPosition;
  static bool _isInitialized = false;

  /// Initialize the service (simulate loading from storage)
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      // In a real app, you would load from SharedPreferences or local database
      // For now, we just mark as initialized
      _isInitialized = true;
    } catch (e) {
      print('Error initializing BookmarkService: $e');
    }
  }

  /// Save a bookmark
  static Future<bool> saveBookmark(Bookmark bookmark) async {
    try {
      await initialize();
      
      // Remove existing bookmark with same location
      _bookmarks.removeWhere((b) => 
          b.surahNumber == bookmark.surahNumber && 
          b.verseNumber == bookmark.verseNumber);
      
      _bookmarks.insert(0, bookmark);
      
      // Keep only last 50 bookmarks
      if (_bookmarks.length > 50) {
        _bookmarks.removeRange(50, _bookmarks.length);
      }
      
      return true;
    } catch (e) {
      print('Error saving bookmark: $e');
      return false;
    }
  }

  /// Get all bookmarks
  static List<Bookmark> getBookmarks() {
    return List.from(_bookmarks);
  }

  /// Delete a bookmark
  static Future<bool> deleteBookmark(String bookmarkId) async {
    try {
      _bookmarks.removeWhere((b) => b.id == bookmarkId);
      return true;
    } catch (e) {
      print('Error deleting bookmark: $e');
      return false;
    }
  }

  /// Save last reading position
  static Future<void> saveLastPosition(Bookmark bookmark) async {
    try {
      _lastPosition = bookmark;
    } catch (e) {
      print('Error saving last position: $e');
    }
  }

  /// Get last reading position
  static Bookmark? getLastPosition() {
    return _lastPosition;
  }

  /// Generate a unique bookmark ID
  static String generateBookmarkId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }

  /// Clear all bookmarks
  static Future<void> clearAllBookmarks() async {
    try {
      _bookmarks.clear();
      _lastPosition = null;
    } catch (e) {
      print('Error clearing bookmarks: $e');
    }
  }

  /// Get bookmarks for a specific surah
  static List<Bookmark> getBookmarksForSurah(int surahNumber) {
    return _bookmarks.where((b) => b.surahNumber == surahNumber).toList();
  }

  /// Check if a verse is bookmarked
  static bool isBookmarked(int surahNumber, int verseNumber) {
    return _bookmarks.any((b) => 
        b.surahNumber == surahNumber && b.verseNumber == verseNumber);
  }
}

/// Bookmark model
class Bookmark {
  final String id;
  final int surahNumber;
  final int verseNumber;
  final int? pageNumber;
  final DateTime timestamp;
  final String? note;

  Bookmark({
    required this.id,
    required this.surahNumber,
    required this.verseNumber,
    this.pageNumber,
    required this.timestamp,
    this.note,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'surahNumber': surahNumber,
    'verseNumber': verseNumber,
    'pageNumber': pageNumber,
    'timestamp': timestamp.toIso8601String(),
    'note': note,
  };

  factory Bookmark.fromJson(Map<String, dynamic> json) => Bookmark(
    id: json['id'],
    surahNumber: json['surahNumber'],
    verseNumber: json['verseNumber'],
    pageNumber: json['pageNumber'],
    timestamp: DateTime.parse(json['timestamp']),
    note: json['note'],
  );

  Bookmark copyWith({
    String? id,
    int? surahNumber,
    int? verseNumber,
    int? pageNumber,
    DateTime? timestamp,
    String? note,
  }) => Bookmark(
    id: id ?? this.id,
    surahNumber: surahNumber ?? this.surahNumber,
    verseNumber: verseNumber ?? this.verseNumber,
    pageNumber: pageNumber ?? this.pageNumber,
    timestamp: timestamp ?? this.timestamp,
    note: note ?? this.note,
  );
}