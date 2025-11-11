// ignore_for_file: prefer_final_fields, use_rethrow_when_possible

import 'package:daleel_elmouslim/services/mushaf_page_services.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:quran/quran.dart' as quran;
import 'package:daleel_elmouslim/models/surah_model.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'dart:math' as math;

// Theme modes enum
enum QuranThemeMode { modern, traditional }

// Add missing model classes
class VerseInfo {
  final int surahNumber;
  final int verseNumber;
  final String arabicText;
  final String? translation;
  final bool isSajdahVerse;

  VerseInfo({
    required this.surahNumber,
    required this.verseNumber,
    required this.arabicText,
    this.translation,
    required this.isSajdahVerse,
  });
}

class ReadingPreferences {
  final double fontSize;
  final QuranThemeMode themeMode;

  const ReadingPreferences({
    required this.fontSize,
    required this.themeMode,
  });

  ReadingPreferences copyWith({
    double? fontSize,
    QuranThemeMode? themeMode,
  }) {
    return ReadingPreferences(
      fontSize: fontSize ?? this.fontSize,
      themeMode: themeMode ?? this.themeMode,
    );
  }
}

class Bookmark {
  final String id;
  final int surahNumber;
  final int verseNumber;
  final DateTime timestamp;
  final String note;
  final int? pageNumber;

  Bookmark({
    required this.id,
    required this.surahNumber,
    required this.verseNumber,
    required this.timestamp,
    required this.note,
    this.pageNumber,
  });
}

// Enhanced theme configuration class
class QuranTheme {
  final Color backgroundColor;
  final Color containerColor;
  final Color textColor;
  final Color accentColor;
  final Color verseNumberColor;
  final Color verseNumberBackground;
  final Color borderColor;
  final Color buttonColor;
  final Color shadowColor;
  final Color headerGradientStart;
  final Color headerGradientEnd;
  final Color cardShadowColor;
  final Color highlightColor;

  const QuranTheme({
    required this.backgroundColor,
    required this.containerColor,
    required this.textColor,
    required this.accentColor,
    required this.verseNumberColor,
    required this.verseNumberBackground,
    required this.borderColor,
    required this.buttonColor,
    required this.shadowColor,
    required this.headerGradientStart,
    required this.headerGradientEnd,
    required this.cardShadowColor,
    required this.highlightColor,
  });

  static const QuranTheme modern = QuranTheme(
    backgroundColor: Color(0xFF0A1628),
    containerColor: Color(0xFF0F1E33),
    textColor: Color(0xFFE8F4F8),
    accentColor: Color(0xFF00D4AA),
    verseNumberColor: Color(0xFFFFFFFF),
    verseNumberBackground: Color(0xFF00D4AA),
    borderColor: Color(0xFF00D4AA),
    buttonColor: Color(0xFF00D4AA),
    shadowColor: Color(0xFF000000),
    headerGradientStart: Color(0xFF00D4AA),
    headerGradientEnd: Color(0xFF00A693),
    cardShadowColor: Color(0xFF00D4AA),
    highlightColor: Color(0xFF1DE9B6),
  );

  // Enhanced traditional theme with warmer, more authentic colors
  static const QuranTheme traditional = QuranTheme(
    backgroundColor: Color(0xFFF5F1E8), // Warm cream background
    containerColor: Color(0xFFFFFBF5), // Pure ivory container
    textColor: Color(0xFF2D1B10), // Rich dark brown text
    accentColor: Color(0xFF8B4513), // Saddle brown accent
    verseNumberColor: Color(0xFF654321), // Dark goldenrod verse numbers
    verseNumberBackground: Color(0xFFFFE4B5), // Moccasin background
    borderColor: Color(0xFFCD853F), // Peru gold borders
    buttonColor: Color(0xFF8B4513), // Saddle brown buttons
    shadowColor: Color(0xFFDDD6C1), // Soft beige shadows
    headerGradientStart: Color(0xFFD2691E), // Chocolate gradient start
    headerGradientEnd: Color(0xFFB8860B), // Dark goldenrod gradient end
    cardShadowColor: Color(0xFFDDD6C1), // Matching card shadows
    highlightColor: Color(0xFFDAA520), // Goldenrod highlights
  );
}

// Mock services - replace with your actual implementations
class BookmarkService {
  static List<Bookmark> getBookmarks() => [];
  static Bookmark? getLastPosition() => null;
  static String generateBookmarkId() => DateTime.now().millisecondsSinceEpoch.toString();
  static void saveBookmark(Bookmark bookmark) {}
  static void saveLastPosition(Bookmark bookmark) {}
  static void deleteBookmark(String id) {}
}

class MushafService {
  static int? getNextSurah(int currentSurah) {
    return currentSurah < 114 ? currentSurah + 1 : null;
  }
}

class SurahDetailPage extends StatefulWidget {
  final int surahNumber;
  final SurahInfo? surahInfo;
  final int? startingVerse;

  const SurahDetailPage({
    super.key,
    required this.surahNumber,
    this.surahInfo,
    this.startingVerse,
  });

  @override
  State<SurahDetailPage> createState() => _SurahDetailPageState();
}

class _SurahDetailPageState extends State<SurahDetailPage> {
  late ReadingPreferences _preferences;
  late SurahInfo _surahInfo;
  late ScrollController _scrollController;
  
  List<VerseInfo> _verses = [];
  
  bool _isLoading = true;
  String? _error;

  // Get current theme
  QuranTheme get _currentTheme {
    return _preferences.themeMode == QuranThemeMode.modern
        ? QuranTheme.modern
        : QuranTheme.traditional;
  }

  // Responsive design helpers - Fixed to use MediaQuery.maybeOf or context checks
  double get _screenWidth {
    final mediaQuery = MediaQuery.maybeOf(context);
    return mediaQuery?.size.width ?? 400.0; // Default fallback width
  }
  
  double get _screenHeight {
    final mediaQuery = MediaQuery.maybeOf(context);
    return mediaQuery?.size.height ?? 800.0; // Default fallback height
  }
  
  bool get _isSmallScreen => _screenWidth < 360;
  bool get _isMediumScreen => _screenWidth >= 360 && _screenWidth < 400;
  bool get _isLargeScreen => _screenWidth >= 400;
  
  // Adaptive values based on screen size
  double get _adaptivePadding => _isSmallScreen ? 8.0 : (_isMediumScreen ? 12.0 : 16.0);
  double get _adaptiveMargin => _isSmallScreen ? 4.0 : (_isMediumScreen ? 6.0 : 8.0);
  double get _adaptiveRadius => _isSmallScreen ? 12.0 : (_isMediumScreen ? 16.0 : 20.0);
  double get _baseFontSize => _isSmallScreen ? 16.0 : (_isMediumScreen ? 18.0 : 20.0);

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
    
    // Initialize with default preferences without accessing MediaQuery
    _preferences = const ReadingPreferences(
      fontSize: 18.0, // Default font size - will be updated in didChangeDependencies
      themeMode: QuranThemeMode.traditional,
    );
    
    _initializeSurah();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Now we can safely access MediaQuery and update preferences if needed
    _preferences = ReadingPreferences(
      fontSize: _baseFontSize,
      themeMode: _preferences.themeMode,
    );
  }

  void _initializeSurah() async {
    try {
      if (widget.surahInfo != null) {
        _surahInfo = widget.surahInfo!;
      } else {
        _surahInfo = SurahInfo(
          number: widget.surahNumber,
          arabicName: quran.getSurahNameArabic(widget.surahNumber),
          englishName: quran.getSurahNameEnglish(widget.surahNumber),
          verseCount: quran.getVerseCount(widget.surahNumber),
          placeOfRevelation: quran.getPlaceOfRevelation(widget.surahNumber),
          juzNumber: quran.getJuzNumber(widget.surahNumber, 1),
        );
      }

      await _loadVerses();
      
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = 'خطأ في تحميل السورة: ${e.toString()}';
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _loadVerses() async {
    try {
      final startVerse = widget.startingVerse ?? 1;
      _verses.clear();
      
      // Load all verses for the surah
      for (int i = startVerse; i <= _surahInfo.verseCount; i++) {
        final arabicText = quran.getVerse(widget.surahNumber, i, verseEndSymbol: false);
        _verses.add(VerseInfo(
          surahNumber: widget.surahNumber,
          verseNumber: i,
          arabicText: arabicText,
          translation: null,
          isSajdahVerse: quran.isSajdahVerse(widget.surahNumber, i),
        ));
      }
    } catch (e) {
      print('Error loading verses: $e');
      throw e;
    }
  }

  void _loadNextSurah() async {
    try {
      final nextSurah = MushafService.getNextSurah(widget.surahNumber);
      if (nextSurah != null) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => SurahDetailPage(
              surahNumber: nextSurah,
            ),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('انتهى القرآن الكريم'),
            backgroundColor: _currentTheme.accentColor,
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في تحميل السورة التالية: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  String _convertToArabicNumber(int number) {
    const arabicNumbers = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    return number.toString().split('').map((digit) {
      return arabicNumbers[int.parse(digit)];
    }).join('');
  }

  void _showThemeSelectionDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _currentTheme.containerColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_adaptiveRadius),
          side: BorderSide(color: _currentTheme.borderColor, width: 2),
        ),
        title: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: _adaptivePadding, horizontal: _adaptivePadding * 1.5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
              ),
              child: Text(
                'نمط العرض',
                style: GoogleFonts.amiriQuran(
                  color: Colors.white,
                  fontSize: _baseFontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Container(
              height: 3,
              width: 60,
              margin: EdgeInsets.only(top: _adaptivePadding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _buildThemeOption(
              title: 'النمط التقليدي',
              description: 'خلفية دافئة تشبه المصحف التقليدي',
              mode: QuranThemeMode.traditional,
              colors: [const Color(0xFFF5F1E8), const Color(0xFF8B4513)],
              icon: Icons.book,
            ),
            SizedBox(height: _adaptivePadding),
            _buildThemeOption(
              title: 'النمط العصري',
              description: 'خلفية داكنة مع ألوان حديثة',
              mode: QuranThemeMode.modern,
              colors: [const Color(0xFF0A1628), const Color(0xFF00D4AA)],
              icon: Icons.phone_android,
            ),
          ],
        ),
        actions: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'إغلاق',
                style: GoogleFonts.amiriQuran(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThemeOption({
    required String title,
    required String description,
    required QuranThemeMode mode,
    required List<Color> colors,
    required IconData icon,
  }) {
    final isSelected = _preferences.themeMode == mode;
    
    return GestureDetector(
      onTap: () {
        setState(() {
          _preferences = _preferences.copyWith(themeMode: mode);
        });
        Navigator.pop(context);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: double.infinity,
        padding: EdgeInsets.all(_adaptivePadding),
        decoration: BoxDecoration(
          gradient: isSelected 
            ? LinearGradient(
                colors: [
                  _currentTheme.accentColor.withOpacity(0.1),
                  _currentTheme.highlightColor.withOpacity(0.05),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
          color: isSelected ? null : _currentTheme.containerColor,
          borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
          border: Border.all(
            color: isSelected 
              ? _currentTheme.accentColor 
              : _currentTheme.borderColor.withOpacity(0.3),
            width: isSelected ? 3 : 1,
          ),
          boxShadow: isSelected ? [
            BoxShadow(
              color: _currentTheme.cardShadowColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ] : [],
        ),
        child: Row(
          children: [
            Container(
              width: _isSmallScreen ? 40 : 50,
              height: _isSmallScreen ? 40 : 50,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
                gradient: LinearGradient(
                  colors: colors,
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                border: Border.all(color: colors[1], width: 2),
                boxShadow: [
                  BoxShadow(
                    color: colors[1].withOpacity(0.3),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: _isSmallScreen ? 20 : 24,
              ),
            ),
            SizedBox(width: _adaptivePadding),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.amiriQuran(
                      color: _currentTheme.textColor,
                      fontSize: _baseFontSize - 2,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: GoogleFonts.amiriQuran(
                      color: _currentTheme.textColor.withOpacity(0.7),
                      fontSize: _baseFontSize - 6,
                    ),
                  ),
                ],
              ),
            ),
            AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              child: isSelected
                ? Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: _currentTheme.accentColor,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.check,
                      color: Colors.white,
                      size: 16,
                    ),
                  )
                : Icon(
                    Icons.radio_button_unchecked,
                    color: _currentTheme.textColor.withOpacity(0.3),
                  ),
            ),
          ],
        ),
      ),
    );
  }

  void _showFontSizeDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _currentTheme.containerColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_adaptiveRadius),
          side: BorderSide(color: _currentTheme.borderColor, width: 2),
        ),
        title: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: _adaptivePadding, horizontal: _adaptivePadding * 1.5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
              ),
              child: Text(
                'حجم الخط',
                style: GoogleFonts.amiriQuran(
                  color: Colors.white,
                  fontSize: _baseFontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Container(
              height: 3,
              width: 50,
              margin: EdgeInsets.only(top: _adaptivePadding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
        content: StatefulBuilder(
          builder: (context, setDialogState) => Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: _adaptivePadding, horizontal: _adaptivePadding * 1.5),
                decoration: BoxDecoration(
                  color: _currentTheme.accentColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: _currentTheme.accentColor.withOpacity(0.3)),
                ),
                child: Text(
                  'حجم الخط: ${_preferences.fontSize.toInt()}',
                  style: GoogleFonts.amiriQuran(
                    color: _currentTheme.accentColor,
                    fontSize: _baseFontSize - 2,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              SizedBox(height: _adaptivePadding * 2),
              
              Container(
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _currentTheme.borderColor.withOpacity(0.1),
                      _currentTheme.highlightColor.withOpacity(0.1),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                  border: Border.all(color: _currentTheme.borderColor.withOpacity(0.3)),
                ),
                padding: EdgeInsets.symmetric(horizontal: _adaptivePadding, vertical: _adaptivePadding * 0.5),
                child: SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    activeTrackColor: _currentTheme.accentColor,
                    inactiveTrackColor: _currentTheme.accentColor.withOpacity(0.3),
                    thumbColor: _currentTheme.highlightColor,
                    overlayColor: _currentTheme.highlightColor.withOpacity(0.3),
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: _isSmallScreen ? 12 : 14),
                    overlayShape: RoundSliderOverlayShape(overlayRadius: _isSmallScreen ? 20 : 24),
                    trackHeight: 6,
                  ),
                  child: Slider(
                    value: _preferences.fontSize,
                    min: _baseFontSize - 4,
                    max: _baseFontSize + 14,
                    divisions: 18,
                    onChanged: (value) {
                      setDialogState(() {
                        setState(() {
                          _preferences = _preferences.copyWith(fontSize: value);
                        });
                      });
                    },
                  ),
                ),
              ),
              
              SizedBox(height: _adaptivePadding * 2),
              
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(_adaptivePadding * 1.5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _currentTheme.backgroundColor,
                      _currentTheme.containerColor,
                    ],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                  borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                  border: Border.all(
                    color: _currentTheme.borderColor.withOpacity(0.5),
                    width: 2,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _currentTheme.cardShadowColor.withOpacity(0.4),
                      blurRadius: 8,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Text(
                  'بِسْمِ ٱللَّهِ ٱلرَّحْمَٰنِ ٱلرَّحِيمِ',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.amiriQuran(
                    color: _currentTheme.textColor,
                    fontSize: _preferences.fontSize,
                    fontWeight: FontWeight.w600,
                    height: 1.8,
                  ),
                ),
              ),
            ],
          ),
        ),
        actions: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'تم',
                style: GoogleFonts.amiriQuran(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showBookmarksDialog() {
    final bookmarks = BookmarkService.getBookmarks();
    final lastPosition = BookmarkService.getLastPosition();
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _currentTheme.containerColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_adaptiveRadius),
          side: BorderSide(color: _currentTheme.borderColor, width: 2),
        ),
        title: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: _adaptivePadding, horizontal: _adaptivePadding * 1.5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
              ),
              child: Text(
                'المرجعيات المحفوظة',
                style: GoogleFonts.amiriQuran(
                  color: Colors.white,
                  fontSize: _baseFontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Container(
              height: 3,
              width: 80,
              margin: EdgeInsets.only(top: _adaptivePadding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: _screenHeight * 0.5,
          child: Column(
            children: [
              if (lastPosition != null) ...[
                Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(_adaptivePadding),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        _currentTheme.accentColor.withOpacity(0.15),
                        _currentTheme.highlightColor.withOpacity(0.1),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                    border: Border.all(color: _currentTheme.accentColor, width: 2),
                  ),
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.history, color: _currentTheme.accentColor, size: 20),
                          SizedBox(width: _adaptivePadding * 0.5),
                          Text(
                            'آخر موضع قراءة',
                            style: GoogleFonts.amiriQuran(
                              color: _currentTheme.accentColor,
                              fontWeight: FontWeight.bold,
                              fontSize: _baseFontSize - 4,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: _adaptivePadding * 0.5),
                      ListTile(
                        leading: Container(
                          padding: EdgeInsets.all(_adaptivePadding * 0.5),
                          decoration: BoxDecoration(
                            color: _currentTheme.accentColor.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            Icons.bookmark,
                            color: _currentTheme.accentColor,
                            size: 20,
                          ),
                        ),
                        title: Text(
                          'سورة ${lastPosition.surahNumber} - آية ${lastPosition.verseNumber}',
                          style: GoogleFonts.amiriQuran(
                            color: _currentTheme.textColor,
                            fontSize: _baseFontSize - 5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'حُفظ في ${_formatDate(lastPosition.timestamp)}',
                          style: TextStyle(
                            color: _currentTheme.textColor.withOpacity(0.6), 
                            fontSize: _baseFontSize - 7
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(context);
                          _navigateToBookmark(lastPosition);
                        },
                      ),
                    ],
                  ),
                ),
                SizedBox(height: _adaptivePadding),
              ],
              
              Expanded(
                child: bookmarks.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              padding: EdgeInsets.all(_adaptivePadding * 1.5),
                              decoration: BoxDecoration(
                                color: _currentTheme.textColor.withOpacity(0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.bookmark_border,
                                size: _isSmallScreen ? 40 : 50,
                                color: _currentTheme.textColor.withOpacity(0.4),
                              ),
                            ),
                            SizedBox(height: _adaptivePadding),
                            Text(
                              'لا توجد مرجعيات محفوظة',
                              style: GoogleFonts.amiriQuran(
                                color: _currentTheme.textColor.withOpacity(0.6),
                                fontSize: _baseFontSize - 2,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: bookmarks.length,
                        itemBuilder: (context, index) {
                          final bookmark = bookmarks[index];
                          return Container(
                            width: double.infinity,
                            margin: EdgeInsets.only(bottom: _adaptiveMargin),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  _currentTheme.containerColor,
                                  _currentTheme.backgroundColor.withOpacity(0.3),
                                ],
                              ),
                              border: Border.all(
                                color: _currentTheme.borderColor.withOpacity(0.3),
                              ),
                              borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
                              boxShadow: [
                                BoxShadow(
                                  color: _currentTheme.cardShadowColor.withOpacity(0.2),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: ListTile(
                              leading: Container(
                                padding: EdgeInsets.all(_adaptivePadding * 0.5),
                                decoration: BoxDecoration(
                                  color: _currentTheme.accentColor.withOpacity(0.2),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Icon(
                                  Icons.bookmark,
                                  color: _currentTheme.accentColor,
                                  size: 18,
                                ),
                              ),
                              title: Text(
                                'سورة ${bookmark.surahNumber} - آية ${bookmark.verseNumber}',
                                style: GoogleFonts.amiriQuran(
                                  color: _currentTheme.textColor,
                                  fontSize: _baseFontSize - 5,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              subtitle: Text(
                                _formatDate(bookmark.timestamp),
                                style: TextStyle(
                                  color: _currentTheme.textColor.withOpacity(0.6),
                                  fontSize: _baseFontSize - 8,
                                ),
                              ),
                              trailing: IconButton(
                                icon: Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Icon(
                                    Icons.delete,
                                    color: Colors.red,
                                    size: 16,
                                  ),
                                ),
                                onPressed: () {
                                  BookmarkService.deleteBookmark(bookmark.id);
                                  Navigator.pop(context);
                                  _showBookmarksDialog();
                                },
                              ),
                              onTap: () {
                                Navigator.pop(context);
                                _navigateToBookmark(bookmark);
                              },
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
        actions: [
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.transparent,
                foregroundColor: Colors.white,
                shadowColor: Colors.transparent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              child: Text(
                'إغلاق',
                style: GoogleFonts.amiriQuran(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _navigateToBookmark(Bookmark bookmark) {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => SurahDetailPage(
          surahNumber: bookmark.surahNumber,
          startingVerse: bookmark.verseNumber,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year} ${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  void _showBookmarkDialog([int? suggestedVerse]) {
    final TextEditingController noteController = TextEditingController();
    final TextEditingController verseController = TextEditingController();
    
    // Set default verse number
    if (suggestedVerse != null) {
      verseController.text = suggestedVerse.toString();
    }
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: _currentTheme.containerColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(_adaptiveRadius),
          side: BorderSide(color: _currentTheme.borderColor, width: 2),
        ),
        title: Column(
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: _adaptivePadding, horizontal: _adaptivePadding * 1.5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
              ),
              child: Text(
                'إضافة مرجعية',
                style: GoogleFonts.amiriQuran(
                  color: Colors.white,
                  fontSize: _baseFontSize,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            Container(
              height: 3,
              width: 60,
              margin: EdgeInsets.only(top: _adaptivePadding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                ),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: _adaptivePadding, horizontal: _adaptivePadding * 1.5),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _currentTheme.accentColor.withOpacity(0.1),
                    _currentTheme.highlightColor.withOpacity(0.05),
                  ],
                ),
                borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
                border: Border.all(color: _currentTheme.accentColor.withOpacity(0.3)),
              ),
              child: Text(
                'سورة ${_surahInfo.arabicName}',
                style: GoogleFonts.amiriQuran(
                  color: _currentTheme.accentColor,
                  fontSize: _baseFontSize - 2,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            SizedBox(height: _adaptivePadding * 1.5),
            
            // Verse number input
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _currentTheme.backgroundColor.withOpacity(0.3),
                    _currentTheme.containerColor,
                  ],
                ),
                borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                boxShadow: [
                  BoxShadow(
                    color: _currentTheme.cardShadowColor.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: verseController,
                keyboardType: TextInputType.number,
                style: TextStyle(color: _currentTheme.textColor, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center,
                decoration: InputDecoration(
                  labelText: 'رقم الآية',
                  labelStyle: TextStyle(color: _currentTheme.accentColor, fontWeight: FontWeight.w600),
                  hintText: 'أدخل رقم الآية (١-${_convertToArabicNumber(_surahInfo.verseCount)})',
                  hintStyle: TextStyle(
                    color: _currentTheme.textColor.withOpacity(0.6),
                    fontSize: _baseFontSize - 4,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                    borderSide: BorderSide(color: _currentTheme.accentColor, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                    borderSide: BorderSide(color: _currentTheme.borderColor.withOpacity(0.3)),
                  ),
                  filled: true,
                  fillColor: Colors.transparent,
                  prefixIcon: Container(
                    margin: EdgeInsets.all(_adaptivePadding * 0.5),
                    decoration: BoxDecoration(
                      color: _currentTheme.accentColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.format_list_numbered, color: _currentTheme.accentColor),
                  ),
                ),
              ),
            ),
            
            SizedBox(height: _adaptivePadding),
            
            // Note input
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _currentTheme.backgroundColor.withOpacity(0.3),
                    _currentTheme.containerColor,
                  ],
                ),
                borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                boxShadow: [
                  BoxShadow(
                    color: _currentTheme.cardShadowColor.withOpacity(0.2),
                    blurRadius: 4,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: noteController,
                style: TextStyle(color: _currentTheme.textColor),
                maxLines: 3,
                decoration: InputDecoration(
                  labelText: 'ملاحظة',
                  labelStyle: TextStyle(color: _currentTheme.accentColor, fontWeight: FontWeight.w600),
                  hintText: 'إضافة ملاحظة (اختياري)...',
                  hintStyle: TextStyle(
                    color: _currentTheme.textColor.withOpacity(0.6),
                    fontSize: _baseFontSize - 4,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                    borderSide: BorderSide(color: _currentTheme.accentColor, width: 2),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                    borderSide: BorderSide(color: _currentTheme.borderColor.withOpacity(0.3)),
                  ),
                  filled: true,
                  fillColor: Colors.transparent,
                  prefixIcon: Container(
                    margin: EdgeInsets.all(_adaptivePadding * 0.5),
                    decoration: BoxDecoration(
                      color: _currentTheme.accentColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.note_add, color: _currentTheme.accentColor),
                  ),
                ),
              ),
            ),
          ],
        ),
        actions: [
          Row(
            children: [
              Expanded(
                child: TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(
                    'إلغاء',
                    style: GoogleFonts.amiriQuran(
                      color: _currentTheme.textColor.withOpacity(0.6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              SizedBox(width: _adaptiveMargin),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                    ),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      final verseNumber = int.tryParse(verseController.text.trim());
                      if (verseNumber == null || verseNumber < 1 || verseNumber > _surahInfo.verseCount) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('رقم الآية يجب أن يكون بين ١ و ${_convertToArabicNumber(_surahInfo.verseCount)}'),
                            backgroundColor: Colors.red,
                          ),
                        );
                        return;
                      }
                      
                      _saveBookmark(verseNumber, noteController.text.trim());
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: Text(
                      'حفظ',
                      style: GoogleFonts.amiriQuran(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _saveBookmark([int? specificVerse, String? note]) {
    try {
      // Use specific verse or first visible verse for bookmark
      final verse = specificVerse ?? (_verses.isNotEmpty ? _verses.first.verseNumber : 1);
      final bookmark = Bookmark(
        id: BookmarkService.generateBookmarkId(),
        surahNumber: widget.surahNumber,
        verseNumber: verse,
        timestamp: DateTime.now(),
        note: note ?? 'موضع القراءة',
      );
      
      BookmarkService.saveBookmark(bookmark);
      BookmarkService.saveLastPosition(bookmark);
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('تم حفظ موضع القراءة للآية ${_convertToArabicNumber(verse)}'),
          backgroundColor: _currentTheme.accentColor,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('خطأ في حفظ الموضع: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _buildVerseNumber(int verseNumber, bool isSajdah) {
    final verseNumberSize = _isSmallScreen ? 26.0 : (_isMediumScreen ? 30.0 : 34.0);
    
    return GestureDetector(
      onTap: () => _showBookmarkDialog(verseNumber),
      child: Container(
        width: verseNumberSize,
        height: verseNumberSize,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: isSajdah 
            ? RadialGradient(
                colors: [
                  const Color(0xFF9C27B0).withOpacity(0.9),
                  const Color(0xFF7B1FA2),
                ],
              )
            : _preferences.themeMode == QuranThemeMode.traditional
              ? RadialGradient(
                  colors: [
                    _currentTheme.verseNumberBackground,
                    _currentTheme.verseNumberBackground.withOpacity(0.8),
                  ],
                )
              : RadialGradient(
                  colors: [
                    _currentTheme.verseNumberBackground.withOpacity(0.9),
                    _currentTheme.accentColor,
                  ],
                ),
          border: Border.all(
            color: isSajdah 
              ? const Color(0xFF4A148C)
              : _preferences.themeMode == QuranThemeMode.traditional
                ? _currentTheme.borderColor
                : _currentTheme.accentColor,
            width: _preferences.themeMode == QuranThemeMode.traditional ? 2.5 : 1.5,
          ),
          boxShadow: [
            BoxShadow(
              color: (isSajdah 
                ? const Color(0xFF9C27B0) 
                : _currentTheme.accentColor).withOpacity(0.4),
              blurRadius: _preferences.themeMode == QuranThemeMode.traditional ? 6 : 4,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Stack(
          children: [
            if (_preferences.themeMode == QuranThemeMode.traditional)
              Positioned.fill(
                child: CustomPaint(
                  painter: TraditionalVerseNumberPainter(color: _currentTheme.borderColor),
                ),
              )
            else
              Positioned.fill(
                child: CustomPaint(
                  painter: ModernVerseNumberOrnamentPainter(),
                ),
              ),
            Center(
              child: Text(
                _convertToArabicNumber(verseNumber),
                style: GoogleFonts.amiriQuran(
                  color: _preferences.themeMode == QuranThemeMode.traditional
                    ? _currentTheme.verseNumberColor
                    : Colors.white,
                  fontSize: _isSmallScreen ? 10 : (_isMediumScreen ? 11 : 12),
                  fontWeight: FontWeight.bold,
                  shadows: _preferences.themeMode == QuranThemeMode.traditional
                    ? [
                        Shadow(
                          color: _currentTheme.shadowColor.withOpacity(0.3),
                          offset: const Offset(0.5, 0.5),
                          blurRadius: 1,
                        ),
                      ]
                    : [
                        Shadow(
                          color: Colors.black.withOpacity(0.7),
                          offset: const Offset(0.5, 0.5),
                          blurRadius: 1,
                        ),
                      ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: _currentTheme.backgroundColor,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: EdgeInsets.all(_adaptivePadding * 1.5),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _currentTheme.accentColor.withOpacity(0.1),
                      _currentTheme.highlightColor.withOpacity(0.1),
                    ],
                  ),
                  shape: BoxShape.circle,
                ),
                child: CircularProgressIndicator(
                  color: _currentTheme.accentColor,
                  strokeWidth: 3,
                ),
              ),
              SizedBox(height: _adaptivePadding * 2),
              Text(
                'جارِ تحميل المصحف الشريف...',
                style: GoogleFonts.amiriQuran(
                  color: _currentTheme.textColor,
                  fontSize: _baseFontSize,
                  fontWeight: FontWeight.w600,
                ),
              ),
              SizedBox(height: _adaptivePadding),
              Text(
                'يرجى الانتظار قليلاً',
                style: GoogleFonts.amiriQuran(
                  color: _currentTheme.textColor.withOpacity(0.6),
                  fontSize: _baseFontSize - 4,
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (_error != null) {
      return Scaffold(
        backgroundColor: _currentTheme.backgroundColor,
        appBar: AppBar(
          backgroundColor: _currentTheme.accentColor,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          flexibleSpace: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
          ),
        ),
        body: Center(
          child: Padding(
            padding: EdgeInsets.all(_adaptivePadding * 2),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: EdgeInsets.all(_adaptivePadding * 1.5),
                  decoration: BoxDecoration(
                    color: Colors.red.withOpacity(0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.error_outline,
                    size: _isSmallScreen ? 60 : 80,
                    color: Colors.red.withOpacity(0.7),
                  ),
                ),
                SizedBox(height: _adaptivePadding * 2),
                Text(
                  _error!,
                  style: GoogleFonts.amiriQuran(
                    color: _currentTheme.textColor,
                    fontSize: _baseFontSize - 2,
                    fontWeight: FontWeight.w500,
                  ),
                  textAlign: TextAlign.center,
                ),
                SizedBox(height: _adaptivePadding * 2),
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                    ),
                    borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                  ),
                  child: ElevatedButton(
                    onPressed: () {
                      setState(() {
                        _isLoading = true;
                        _error = null;
                      });
                      _initializeSurah();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      foregroundColor: Colors.white,
                      shadowColor: Colors.transparent,
                      padding: EdgeInsets.symmetric(horizontal: _adaptivePadding * 2, vertical: _adaptivePadding),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                      ),
                    ),
                    child: Text(
                      'إعادة المحاولة',
                      style: GoogleFonts.amiriQuran(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: _currentTheme.backgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(child: _buildScrollableContent()),
          ],
        ),
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(_adaptiveRadius * 0.8),
          boxShadow: [
            BoxShadow(
              color: _currentTheme.cardShadowColor.withOpacity(0.4),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: _loadNextSurah,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Icon(Icons.skip_next, color: Colors.white, size: _isSmallScreen ? 24 : 28),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: _adaptivePadding * 1.5, vertical: _adaptivePadding),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
        ),
        boxShadow: [
          BoxShadow(
            color: _currentTheme.cardShadowColor.withOpacity(0.4),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
            ),
            child: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          
          Expanded(
            child: Container(
              margin: EdgeInsets.symmetric(horizontal: _adaptivePadding),
              padding: EdgeInsets.symmetric(vertical: _adaptivePadding * 0.5),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.1),
                borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                border: Border.all(color: Colors.white.withOpacity(0.3)),
              ),
              child: Text(
                _surahInfo.arabicName,
                textAlign: TextAlign.center,
                style: GoogleFonts.amiriQuran(
                  color: Colors.white,
                  fontSize: _isSmallScreen ? 18 : (_isMediumScreen ? 20 : 22),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          
          Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
            ),
            child: PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert, color: Colors.white),
              color: _currentTheme.containerColor,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(_adaptiveRadius * 0.75),
                side: BorderSide(color: _currentTheme.borderColor.withOpacity(0.3)),
              ),
              onSelected: (value) {
                switch (value) {
                  case 'bookmark':
                    _showBookmarkDialog();
                    break;
                  case 'bookmarks':
                    _showBookmarksDialog();
                    break;
                  case 'font_size':
                    _showFontSizeDialog();
                    break;
                  case 'theme':
                    _showThemeSelectionDialog();
                    break;
                }
              },
              itemBuilder: (context) => [
                _buildPopupMenuItem('bookmark', Icons.bookmark_add, 'حفظ موضع'),
                _buildPopupMenuItem('bookmarks', Icons.bookmarks, 'المرجعيات'),
                _buildPopupMenuItem('font_size', Icons.text_fields, 'حجم الخط'),
                _buildPopupMenuItem('theme', Icons.palette, 'نمط العرض'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  PopupMenuItem<String> _buildPopupMenuItem(String value, IconData icon, String title) {
    return PopupMenuItem(
      value: value,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: _adaptivePadding * 0.5),
        child: Row(
          children: [
            Container(
              padding: EdgeInsets.all(_adaptivePadding * 0.5),
              decoration: BoxDecoration(
                color: _currentTheme.accentColor.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: _currentTheme.accentColor, size: 18),
            ),
            SizedBox(width: _adaptivePadding),
            Text(
              title,
              style: GoogleFonts.amiriQuran(
                color: _currentTheme.textColor,
                fontWeight: FontWeight.w600,
                fontSize: _baseFontSize - 4,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildScrollableContent() {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.all(_adaptiveMargin),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _currentTheme.containerColor,
            _currentTheme.backgroundColor.withOpacity(0.8),
          ],
        ),
        borderRadius: BorderRadius.circular(_adaptiveRadius),
        border: Border.all(
          color: _currentTheme.borderColor.withOpacity(0.4),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _currentTheme.cardShadowColor.withOpacity(0.4),
            blurRadius: 15,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(_adaptiveRadius - 2),
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: EdgeInsets.all(_adaptivePadding * 1.5),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Surah header info
              _buildSurahHeader(),
              SizedBox(height: _adaptivePadding * 2),
              
              // Basmala (except for At-Tawbah)
              if (widget.surahNumber != 9) ...[
                _buildBasmala(),
                SizedBox(height: _adaptivePadding * 1.5),
              ],
              
              // Verses
              _buildVersesContent(),
              
              SizedBox(height: _adaptivePadding * 1.5),
              
              // Instruction text
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(_adaptivePadding),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [
                      _currentTheme.accentColor.withOpacity(0.1),
                      _currentTheme.highlightColor.withOpacity(0.05),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
                  border: Border.all(
                    color: _currentTheme.accentColor.withOpacity(0.3),
                  ),
                ),
                child: Row(
                  children: [
                    Container(
                      padding: EdgeInsets.all(_adaptivePadding * 0.5),
                      decoration: BoxDecoration(
                        color: _currentTheme.accentColor.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        Icons.info_outline,
                        color: _currentTheme.accentColor,
                        size: 20,
                      ),
                    ),
                    SizedBox(width: _adaptivePadding),
                    Expanded(
                      child: Text(
                        'اضغط على رقم الآية لإضافة مرجعية',
                        style: GoogleFonts.amiriQuran(
                          color: _currentTheme.accentColor,
                          fontSize: _baseFontSize - 4,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSurahHeader() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(_adaptivePadding * 1.5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            _currentTheme.accentColor.withOpacity(0.1),
            _currentTheme.highlightColor.withOpacity(0.05),
          ],
        ),
        borderRadius: BorderRadius.circular(_adaptiveRadius * 0.8),
        border: Border.all(
          color: _currentTheme.accentColor.withOpacity(0.3),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: _currentTheme.cardShadowColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(vertical: _adaptivePadding, horizontal: _adaptivePadding * 1.5),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [_currentTheme.headerGradientStart, _currentTheme.headerGradientEnd],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(_adaptiveRadius * 0.6),
              boxShadow: [
                BoxShadow(
                  color: _currentTheme.cardShadowColor.withOpacity(0.4),
                  blurRadius: 6,
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Text(
              _surahInfo.arabicName,
              style: GoogleFonts.amiriQuran(
                color: Colors.white,
                fontSize: _preferences.fontSize + (_isSmallScreen ? 4 : 6),
                fontWeight: FontWeight.bold,
                height: 1.3,
                shadows: [
                  Shadow(
                    color: Colors.black.withOpacity(0.3),
                    offset: const Offset(1, 1),
                    blurRadius: 2,
                  ),
                ],
              ),
              textAlign: TextAlign.center,
            ),
          ),
          SizedBox(height: _adaptivePadding),
          Container(
            height: 3,
            width: _screenWidth * 0.25,
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Colors.transparent,
                  _currentTheme.accentColor,
                  _currentTheme.highlightColor,
                  Colors.transparent,
                ],
              ),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          SizedBox(height: _adaptivePadding),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildInfoCard(
                icon: Icons.format_list_numbered,
                label: 'عدد الآيات',
                value: _convertToArabicNumber(_surahInfo.verseCount),
              ),
              Container(
                height: 40,
                width: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      _currentTheme.borderColor.withOpacity(0.5),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              _buildInfoCard(
                icon: _surahInfo.placeOfRevelation == 'Makkah' ? Icons.location_city : Icons.mosque,
                label: 'النزول',
                value: _surahInfo.placeOfRevelation == 'Makkah' ? 'مكية' : 'مدنية',
              ),
              Container(
                height: 40,
                width: 1,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.transparent,
                      _currentTheme.borderColor.withOpacity(0.5),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
              _buildInfoCard(
                icon: Icons.menu_book,
                label: 'الجزء',
                value: _convertToArabicNumber(_surahInfo.juzNumber),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Container(
          padding: EdgeInsets.all(_adaptivePadding * 0.5),
          decoration: BoxDecoration(
            color: _currentTheme.accentColor.withOpacity(0.2),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            color: _currentTheme.accentColor,
            size: _isSmallScreen ? 16 : 18,
          ),
        ),
        SizedBox(height: _adaptivePadding * 0.5),
        Text(
          value,
          style: GoogleFonts.amiriQuran(
            color: _currentTheme.textColor,
            fontSize: _baseFontSize - 4,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: GoogleFonts.amiriQuran(
            color: _currentTheme.textColor.withOpacity(0.7),
            fontSize: _baseFontSize - 8,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Widget _buildBasmala() {
    return Center(
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(vertical: _adaptivePadding * 1.5, horizontal: _adaptivePadding * 2),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              _currentTheme.backgroundColor,
              _currentTheme.containerColor.withOpacity(0.8),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
          borderRadius: BorderRadius.circular(_adaptiveRadius * 0.8),
          border: Border.all(
            color: _currentTheme.borderColor.withOpacity(0.4),
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: _currentTheme.cardShadowColor.withOpacity(0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(_adaptivePadding),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    _currentTheme.accentColor.withOpacity(0.1),
                    _currentTheme.highlightColor.withOpacity(0.05),
                  ],
                ),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.star,
                color: _currentTheme.accentColor,
                size: _isSmallScreen ? 20 : 24,
              ),
            ),
            SizedBox(height: _adaptivePadding),
            Text(
              quran.basmala,
              style: GoogleFonts.amiriQuran(
                color: _currentTheme.textColor,
                fontSize: _preferences.fontSize + (_isSmallScreen ? 2 : 4),
                fontWeight: FontWeight.w700,
                height: 2.0,
                letterSpacing: 1.2,
                shadows: _preferences.themeMode == QuranThemeMode.traditional
                  ? [
                      Shadow(
                        color: _currentTheme.shadowColor.withOpacity(0.2),
                        offset: const Offset(0.5, 0.5),
                        blurRadius: 1,
                      ),
                    ]
                  : [],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVersesContent() {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(_adaptivePadding * 1.5),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            _currentTheme.containerColor,
            _currentTheme.backgroundColor.withOpacity(0.5),
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
        borderRadius: BorderRadius.circular(_adaptiveRadius * 0.8),
        border: Border.all(
          color: _currentTheme.borderColor.withOpacity(0.3),
          width: 1,
        ),
        boxShadow: [
          BoxShadow(
            color: _currentTheme.cardShadowColor.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: RichText(
        textAlign: TextAlign.justify,
        textDirection: TextDirection.rtl,
        text: TextSpan(
          children: _buildVersesTextSpans(),
        ),
      ),
    );
  }

  List<InlineSpan> _buildVersesTextSpans() {
    List<InlineSpan> spans = [];
    
    for (int i = 0; i < _verses.length; i++) {
      final verse = _verses[i];
      
      // Add verse text
      spans.add(
        TextSpan(
          text: verse.arabicText,
          style: GoogleFonts.amiriQuran(
            color: _currentTheme.textColor,
            fontSize: _preferences.fontSize,
            height: _isSmallScreen ? 2.2 : (_isMediumScreen ? 2.4 : 2.6),
            fontWeight: FontWeight.w500,
            letterSpacing: _isSmallScreen ? 0.5 : 0.8,
            shadows: _preferences.themeMode == QuranThemeMode.traditional
              ? [
                  Shadow(
                    color: _currentTheme.shadowColor.withOpacity(0.2),
                    offset: const Offset(0.3, 0.3),
                    blurRadius: 0.5,
                  ),
                ]
              : [
                  Shadow(
                    color: Colors.black.withOpacity(0.3),
                    offset: const Offset(0.3, 0.3),
                    blurRadius: 0.5,
                  ),
                ],
          ),
        ),
      );
      
      // Add space before verse number
      spans.add(
        TextSpan(
          text: ' ',
          style: GoogleFonts.amiriQuran(fontSize: 8),
        ),
      );
      
      // Add verse number
      spans.add(
        WidgetSpan(
          child: Container(
            margin: EdgeInsets.symmetric(horizontal: _isSmallScreen ? 2 : 4),
            child: _buildVerseNumber(verse.verseNumber, verse.isSajdahVerse),
          ),
        ),
      );
      
      // Add spacing between verses (except for the last verse)
      if (i < _verses.length - 1) {
        spans.add(
          TextSpan(
            text: _isSmallScreen ? ' ' : '  ',
            style: GoogleFonts.amiriQuran(fontSize: _isSmallScreen ? 8 : 12),
          ),
        );
      }
    }
    
    return spans;
  }
}

// Custom Painters for ornamental designs
class TraditionalVerseNumberPainter extends CustomPainter {
  final Color color;

  TraditionalVerseNumberPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color.withOpacity(0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.35;
    
    // Draw decorative border pattern
    for (int i = 0; i < 8; i++) {
      final angle = (i * 45) * (math.pi / 180);
      final x1 = center.dx + (radius * 0.7) * math.cos(angle);
      final y1 = center.dy + (radius * 0.7) * math.sin(angle);
      final x2 = center.dx + radius * math.cos(angle);
      final y2 = center.dy + radius * math.sin(angle);
      
      canvas.drawLine(Offset(x1, y1), Offset(x2, y2), paint);
    }
    
    // Draw inner circle
    paint.strokeWidth = 0.8;
    canvas.drawCircle(center, radius * 0.6, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class ModernVerseNumberOrnamentPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.2)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 0.8;

    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.3;
    
    // Draw modern geometric pattern
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60) * (math.pi / 180);
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      
      canvas.drawLine(center, Offset(x, y), paint);
    }
    
    // Draw connecting arcs
    paint.style = PaintingStyle.stroke;
    paint.strokeWidth = 0.5;
    for (int i = 0; i < 6; i++) {
      final startAngle = (i * 60) * (math.pi / 180);
      const sweepAngle = (30) * (math.pi / 180);
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius * 0.8),
        startAngle,
        sweepAngle,
        false,
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}