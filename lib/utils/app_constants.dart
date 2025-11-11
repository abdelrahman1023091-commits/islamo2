// app_constants.dart - MODERNIZED VERSION
// Updated with 2025 design trends: Emerald-Teal-Gold palette

import 'package:flutter/material.dart';

/// App-wide constants for colors, sizes, and strings
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // ==================== MODERN COLOR PALETTE 2025 ====================
  
  /// Primary modern teal color - luxurious and Islamic
  static const Color primaryTeal = Color(0xFF00B8A9);
  
  /// Deep teal for depth
  static const Color deepTeal = Color(0xFF008E80);
  
  /// Gold accent for Islamic elegance
  static const Color goldAccent = Color(0xFFF6C324);
  
  /// Secondary gold shade
  static const Color lightGold = Color(0xFFFFD966);
  
  /// Navy deep background - professional dark
  static const Color navyDeep = Color(0xFF0A2342);
  
  /// Surface dark for cards
  static const Color surfaceDark = Color(0xFF152B47);
  
  /// Surface light for elevated elements
  static const Color surfaceLight = Color(0xFF1E3A5F);
  
  /// Cream white for soft contrast
  static const Color creamWhite = Color(0xFFFFF8E7);
  
  /// Soft gold for backgrounds
  static const Color softGold = Color(0xFFFFF4E3);
  
  // Status colors
  static const Color successGreen = Color(0xFF4CAF50);
  static const Color warningOrange = Color(0xFFFF9800);
  static const Color errorRed = Color(0xFFF44336);
  static const Color infoBlue = Color(0xFF2196F3);
  
  // Text colors
  static const Color textPrimary = Color(0xFFFFFFFF);
  static const Color textSecondary = Color(0xFFB8BEC3);
  static const Color textTertiary = Color(0xFF6B7280);
  static const Color textOnLight = Color(0xFF1F2937);
  
  // Legacy support (backwards compatibility)
  static const Color primaryGreen = primaryTeal;
  static const Color secondaryGreen = deepTeal;
  static const Color darkBackground = navyDeep;
  static const Color surfaceColor = surfaceDark;
  static const Color lightBackground = creamWhite;
  static const Color textOnDark = textPrimary;
  static const Color textOnLight2 = textOnLight;

  // ==================== MODERN GRADIENTS ====================
  
  /// Primary teal gradient - main brand gradient
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryTeal, deepTeal],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// Gold gradient for premium features
  static const LinearGradient goldGradient = LinearGradient(
    colors: [goldAccent, lightGold],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// Navy gradient for backgrounds
  static const LinearGradient navyGradient = LinearGradient(
    colors: [navyDeep, surfaceDark],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );
  
  /// Teal to gold gradient - premium look
  static const LinearGradient premiumGradient = LinearGradient(
    colors: [primaryTeal, goldAccent],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// Card gradient with glassmorphism effect
  static LinearGradient glassGradient = LinearGradient(
    colors: [
      Colors.white.withOpacity(0.15),
      Colors.white.withOpacity(0.05),
    ],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  
  /// Shimmer gradient for loading states
  static LinearGradient shimmerGradient = LinearGradient(
    colors: [
      Colors.white.withOpacity(0.1),
      Colors.white.withOpacity(0.3),
      Colors.white.withOpacity(0.1),
    ],
    stops: const [0.0, 0.5, 1.0],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // ==================== MODERN TYPOGRAPHY ====================
  
  /// Arabic font family
  static const String arabicFont = 'Amiri';
  
  /// Display text - largest
  static const TextStyle displayStyle = TextStyle(
    fontSize: 32,
    fontWeight: FontWeight.bold,
    color: textPrimary,
    letterSpacing: -0.5,
  );
  
  /// Large title text style
  static const TextStyle largeTitleStyle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: textPrimary,
    letterSpacing: -0.3,
  );
  
  /// Title text style
  static const TextStyle titleStyle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.bold,
    color: textPrimary,
  );
  
  /// Subtitle text style
  static const TextStyle subtitleStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w600,
    color: textPrimary,
  );
  
  /// Body large text style
  static const TextStyle bodyLargeStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.normal,
    color: textPrimary,
    height: 1.5,
  );
  
  /// Body text style
  static const TextStyle bodyStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.normal,
    color: textSecondary,
    height: 1.5,
  );
  
  /// Caption text style
  static const TextStyle captionStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w400,
    color: textTertiary,
  );
  
  /// Button text style
  static const TextStyle buttonStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    color: textPrimary,
    letterSpacing: 0.5,
  );
  
  /// Quran text style with proper Arabic rendering
  static const TextStyle quranTextStyle = TextStyle(
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 2.2,
    letterSpacing: 0.5,
    color: goldAccent,
    fontFamily: arabicFont,
  );
  
  /// Prayer name style
  static const TextStyle prayerNameStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.bold,
    color: goldAccent,
    letterSpacing: 0.3,
  );
  
  /// Time style
  static const TextStyle timeStyle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    color: primaryTeal,
    letterSpacing: 1.0,
  );

  // ==================== SPACING ====================
  
  static const double paddingXXS = 2.0;
  static const double paddingXS = 4.0;
  static const double paddingS = 8.0;
  static const double paddingM = 16.0;
  static const double paddingL = 24.0;
  static const double paddingXL = 32.0;
  static const double paddingXXL = 48.0;
  
  static const double marginXXS = 2.0;
  static const double marginXS = 4.0;
  static const double marginS = 8.0;
  static const double marginM = 16.0;
  static const double marginL = 24.0;
  static const double marginXL = 32.0;
  static const double marginXXL = 48.0;

  // ==================== SIZES ====================
  
  /// Border radius values
  static const double borderRadiusXS = 4.0;
  static const double borderRadiusS = 8.0;
  static const double borderRadiusM = 16.0;
  static const double borderRadiusL = 24.0;
  static const double borderRadiusXL = 32.0;
  static const double borderRadiusCircle = 999.0;
  
  /// Icon sizes
  static const double iconSizeXS = 16.0;
  static const double iconSizeS = 20.0;
  static const double iconSizeM = 24.0;
  static const double iconSizeL = 32.0;
  static const double iconSizeXL = 48.0;
  static const double iconSizeXXL = 64.0;
  
  /// Elevation values
  static const double elevationNone = 0.0;
  static const double elevationS = 2.0;
  static const double elevationM = 4.0;
  static const double elevationL = 8.0;
  static const double elevationXL = 16.0;
  
  /// Card size
  static const double cardElevation = 4.0;
  static const double buttonElevation = 2.0;

  // ==================== ANIMATION DURATIONS ====================
  
  static const Duration animationFast = Duration(milliseconds: 150);
  static const Duration animationNormal = Duration(milliseconds: 300);
  static const Duration animationSlow = Duration(milliseconds: 500);
  static const Duration animationXSlow = Duration(milliseconds: 800);

  // ==================== STRINGS ====================
  
  static const String appName = 'دليل المسلم';
  static const String appNameEnglish = 'Muslim Guide';
  static const String bismillah = 'بسم الله الرحمن الرحيم';
  static const String loading = 'جاري التحميل...';
  static const String errorGeneral = 'حدث خطأ. يرجى المحاولة مرة أخرى';
  static const String noInternet = 'لا يوجد اتصال بالإنترنت';
  static const String success = 'تم بنجاح';
  
  /// Prayer names in Arabic
  static const List<String> prayerNames = [
    'الفجر',
    'الشروق',
    'الظهر',
    'العصر',
    'المغرب',
    'العشاء',
  ];
  
  /// Prayer names in English
  static const List<String> prayerNamesEnglish = [
    'Fajr',
    'Sunrise',
    'Dhuhr',
    'Asr',
    'Maghrib',
    'Isha',
  ];
  
  /// Days of week in Arabic
  static const List<String> daysOfWeek = [
    'الاثنين',
    'الثلاثاء',
    'الأربعاء',
    'الخميس',
    'الجمعة',
    'السبت',
    'الأحد',
  ];
  
  /// Hijri months in Arabic
  static const List<String> hijriMonths = [
    'محرم',
    'صفر',
    'ربيع الأول',
    'ربيع الثاني',
    'جمادى الأولى',
    'جمادى الآخرة',
    'رجب',
    'شعبان',
    'رمضان',
    'شوال',
    'ذو القعدة',
    'ذو الحجة',
  ];

  // ==================== API ENDPOINTS ====================
  
  static const String prayerTimesApiBase = 'https://api.aladhan.com/v1';
  static const String quranApiBase = 'https://api.alquran.cloud/v1';
  static const String quranAudioBase = 'https://backup.qurango.net/radio';

  // ==================== SHARED PREFERENCES KEYS ====================
  
  static const String keyAzanEnabled = 'azan_enabled';
  static const String keyDarkMode = 'dark_mode_enabled';
  static const String keySelectedLanguage = 'selected_language';
  static const String keyCalculationMethod = 'calculation_method';
  static const String keyLastLocation = 'last_location';
  static const String keyFavoriteVerses = 'favorite_verses';
  static const String keyReadingProgress = 'reading_progress';
  static const String keyDailyStreak = 'daily_streak';
  static const String keyPrayerTimesCache = 'prayer_times_cache';
  static const String keyLastPrayerUpdate = 'last_prayer_update';

  // ==================== MODERN HELPER METHODS ====================
  
  /// Get glassmorphism card decoration
  static BoxDecoration getGlassCard({
    double blur = 10,
    double opacity = 0.1,
    Color? borderColor,
    double borderRadius = borderRadiusM,
  }) {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: [
          Colors.white.withOpacity(opacity),
          Colors.white.withOpacity(opacity * 0.5),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(borderRadius),
      border: Border.all(
        color: borderColor ?? Colors.white.withOpacity(0.2),
        width: 1.5,
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.1),
          blurRadius: 20,
          offset: const Offset(0, 10),
        ),
      ],
    );
  }
  
  /// Get modern card shadow
  static List<BoxShadow> getModernShadow({
    Color? color,
    double blur = 20,
    double spread = 0,
    Offset offset = const Offset(0, 4),
  }) {
    return [
      BoxShadow(
        color: (color ?? Colors.black).withOpacity(0.08),
        blurRadius: blur,
        spreadRadius: spread,
        offset: offset,
      ),
      BoxShadow(
        color: (color ?? Colors.black).withOpacity(0.04),
        blurRadius: blur / 2,
        spreadRadius: spread,
        offset: Offset(offset.dx, offset.dy / 2),
      ),
    ];
  }
  
  /// Get primary glow effect
  static List<BoxShadow> getPrimaryGlow({double intensity = 0.5}) {
    return [
      BoxShadow(
        color: primaryTeal.withOpacity(intensity),
        blurRadius: 20,
        spreadRadius: 2,
      ),
      BoxShadow(
        color: primaryTeal.withOpacity(intensity * 0.5),
        blurRadius: 40,
        spreadRadius: 0,
      ),
    ];
  }
  
  /// Get gold glow effect
  static List<BoxShadow> getGoldGlow({double intensity = 0.4}) {
    return [
      BoxShadow(
        color: goldAccent.withOpacity(intensity),
        blurRadius: 15,
        spreadRadius: 1,
      ),
    ];
  }
  
  /// Get border with primary color
  static Border getPrimaryBorder({double width = 1.5}) {
    return Border.all(
      color: primaryTeal.withOpacity(0.3),
      width: width,
    );
  }
  
  /// Get border with gold color
  static Border getGoldBorder({double width = 1.5}) {
    return Border.all(
      color: goldAccent.withOpacity(0.5),
      width: width,
    );
  }
  
  /// Get rounded corners
  static BorderRadius getRoundedCorners([double radius = borderRadiusM]) {
    return BorderRadius.circular(radius);
  }
  
  /// Get top rounded corners only
  static BorderRadius getTopRoundedCorners([double radius = borderRadiusM]) {
    return BorderRadius.only(
      topLeft: Radius.circular(radius),
      topRight: Radius.circular(radius),
    );
  }
  
  /// Get bottom rounded corners only
  static BorderRadius getBottomRoundedCorners([double radius = borderRadiusM]) {
    return BorderRadius.only(
      bottomLeft: Radius.circular(radius),
      bottomRight: Radius.circular(radius),
    );
  }
}

/// Extension on BuildContext for easy access to theme data
extension ContextExtensions on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get textTheme => Theme.of(this).textTheme;
  ColorScheme get colorScheme => Theme.of(this).colorScheme;
  Size get screenSize => MediaQuery.of(this).size;
  double get screenWidth => MediaQuery.of(this).size.width;
  double get screenHeight => MediaQuery.of(this).size.height;
  bool get isDarkMode => Theme.of(this).brightness == Brightness.dark;
  
  void showSnackBar(String message, {bool isError = false, bool isSuccess = false}) {
    ScaffoldMessenger.of(this).showSnackBar(
      SnackBar(
        content: Text(
          message,
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: isError 
            ? AppConstants.errorRed 
            : isSuccess 
                ? AppConstants.successGreen 
                : AppConstants.primaryTeal,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.borderRadiusS),
        ),
        margin: const EdgeInsets.all(AppConstants.marginM),
        duration: const Duration(seconds: 3),
        action: SnackBarAction(
          label: 'حسناً',
          textColor: Colors.white,
          onPressed: () {
            ScaffoldMessenger.of(this).hideCurrentSnackBar();
          },
        ),
      ),
    );
  }
}

/// Extension on String for common operations
extension StringExtensions on String {
  String toArabicNumbers() {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    
    String result = this;
    for (int i = 0; i < english.length; i++) {
      result = result.replaceAll(english[i], arabic[i]);
    }
    return result;
  }
  
  bool get isArabic {
    return RegExp(r'[\u0600-\u06FF]').hasMatch(this);
  }
  
  String capitalize() {
    if (isEmpty) return this;
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }
}

/// Extension on DateTime for Islamic calendar
extension DateTimeExtensions on DateTime {
  String toArabicDate() {
    return '$day ${AppConstants.hijriMonths[month - 1]} $year';
  }
  
  String get arabicDayName {
    return AppConstants.daysOfWeek[weekday - 1];
  }
  
  bool isSameDay(DateTime other) {
    return year == other.year && month == other.month && day == other.day;
  }
  
  DateTime get startOfDay {
    return DateTime(year, month, day);
  }
  
  DateTime get endOfDay {
    return DateTime(year, month, day, 23, 59, 59);
  }
}