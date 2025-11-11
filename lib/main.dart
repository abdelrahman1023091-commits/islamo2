// main.dart - COMPLETELY FIXED VERSION
// Fixed: CardTheme to use CardThemeData constructor

import 'package:daleel_elmouslim/pages/bottom_nav_bar_page.dart';
import 'package:daleel_elmouslim/services/background_services.dart';
import 'package:daleel_elmouslim/services/notification_services.dart';
import 'package:daleel_elmouslim/services/quran_audio_serviecies.dart';
import 'package:daleel_elmouslim/utils/app_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:permission_handler/permission_handler.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Force portrait orientation
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);
  
  // Initialize timezone data
  tz.initializeTimeZones();
  
  // Initialize notification service
  try {
    await NotificationService.initialize();
    print('✅ Notification service initialized successfully');
  } catch (e) {
    print('❌ Error initializing notification service: $e');
  }
  
  // Initialize background service for 24/7 operation
  try {
    await BackgroundService.initialize();
    print('✅ Background service initialized successfully');
  } catch (e) {
    print('❌ Error initializing background service: $e');
  }
  
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConstants.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        primaryColor: AppConstants.primaryTeal,
        scaffoldBackgroundColor: AppConstants.navyDeep,
        
        // AppBar theme
        appBarTheme: AppBarTheme(
          backgroundColor: AppConstants.navyDeep,
          elevation: 0,
          centerTitle: true,
          titleTextStyle: AppConstants.titleStyle,
          iconTheme: const IconThemeData(color: Colors.white),
          systemOverlayStyle: SystemUiOverlayStyle.light,
        ),
        
        // Color scheme
        colorScheme: ColorScheme.dark(
          primary: AppConstants.primaryTeal,
          secondary: AppConstants.goldAccent,
          surface: AppConstants.surfaceDark,
          background: AppConstants.navyDeep,
          onPrimary: Colors.white,
          onSecondary: Colors.white,
          onSurface: Colors.white,
          onBackground: Colors.white,
        ),
        
        // ✅ FIXED: Card theme with explicit type casting
        cardTheme: CardThemeData(
          color: AppConstants.surfaceDark,
          elevation: AppConstants.elevationM,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.borderRadiusM),
          ),
          clipBehavior: Clip.antiAlias,
        ),
        
        // Button theme
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppConstants.primaryTeal,
            foregroundColor: Colors.white,
            elevation: AppConstants.elevationM,
            padding: const EdgeInsets.symmetric(
              horizontal: AppConstants.paddingL,
              vertical: AppConstants.paddingM,
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppConstants.borderRadiusM),
            ),
            textStyle: AppConstants.buttonStyle,
          ),
        ),
        
        // Icon theme
        iconTheme: const IconThemeData(
          color: Colors.white,
          size: AppConstants.iconSizeM,
        ),
        
        // Text theme
        textTheme: const TextTheme(
          displayLarge: AppConstants.displayStyle,
          displayMedium: AppConstants.largeTitleStyle,
          headlineMedium: AppConstants.titleStyle,
          titleLarge: AppConstants.subtitleStyle,
          bodyLarge: AppConstants.bodyLargeStyle,
          bodyMedium: AppConstants.bodyStyle,
          labelSmall: AppConstants.captionStyle,
        ),
        
        // Floating Action Button theme
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: AppConstants.goldAccent,
          foregroundColor: Colors.white,
          elevation: AppConstants.elevationL,
        ),
        
        // Bottom Navigation Bar theme
        bottomNavigationBarTheme: BottomNavigationBarThemeData(
          backgroundColor: AppConstants.surfaceDark,
          selectedItemColor: AppConstants.goldAccent,
          unselectedItemColor: AppConstants.textSecondary,
          type: BottomNavigationBarType.fixed,
          elevation: AppConstants.elevationL,
        ),
      ),
      home: const AppInitializer(),
    );
  }
}

/// App initializer with splash screen
class AppInitializer extends StatefulWidget {
  const AppInitializer({Key? key}) : super(key: key);

  @override
  State<AppInitializer> createState() => _AppInitializerState();
}

class _AppInitializerState extends State<AppInitializer> 
    with SingleTickerProviderStateMixin {
  bool _isInitialized = false;
  String _initializationStatus = 'جاري التهيئة...';
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    );
    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );
    _animationController.forward();
    _initializeApp();
  }
  
  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  Future<void> _initializeApp() async {
    try {
      // Request permissions
      setState(() => _initializationStatus = 'طلب الصلاحيات...');
      await _requestPermissions();

      // Load settings
      setState(() => _initializationStatus = 'تحميل الإعدادات...');
      await SettingsManager.instance.loadSettings();

      // Initialize audio service
      setState(() => _initializationStatus = 'إعداد الصوتيات...');
      try {
        await QuranAudioService.instance.initialize();
      } catch (e) {
        print('Audio service init warning: $e');
      }

      // Check and update prayer times
      setState(() => _initializationStatus = 'تحديث أوقات الصلاة...');
      await BackgroundService.checkAndUpdatePrayerTimes();

      await Future.delayed(const Duration(seconds: 1));
      
      setState(() => _isInitialized = true);
    } catch (e) {
      print('Initialization error: $e');
      setState(() {
        _initializationStatus = 'تم إكمال التهيئة';
        _isInitialized = true;
      });
    }
  }

  Future<void> _requestPermissions() async {
    try {
      // Notification permission
      await Permission.notification.request();
      
      // Exact alarm permission (Android 12+)
      if (await Permission.scheduleExactAlarm.isDenied) {
        await Permission.scheduleExactAlarm.request();
      }
      
      // Location permission
      await Permission.location.request();
      
      print('✅ All permissions processed');
    } catch (e) {
      print('Permission request error: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_isInitialized) {
      return Scaffold(
        body: Container(
          decoration: BoxDecoration(
            gradient: AppConstants.navyGradient,
          ),
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // App Icon
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                      gradient: AppConstants.premiumGradient,
                      shape: BoxShape.circle,
                      boxShadow: AppConstants.getPrimaryGlow(intensity: 0.6),
                    ),
                    child: const Icon(
                      Icons.mosque,
                      size: 80,
                      color: Colors.white,
                    ),
                  ),
                  
                  const SizedBox(height: AppConstants.paddingXL),
                  
                  // App Name
                  ShaderMask(
                    shaderCallback: (bounds) => AppConstants.goldGradient
                        .createShader(bounds),
                    child: Text(
                      AppConstants.appName,
                      style: AppConstants.displayStyle.copyWith(
                        color: Colors.white,
                        fontSize: 36,
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: AppConstants.paddingXXL),
                  
                  // Loading indicator
                  SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppConstants.goldAccent,
                      ),
                      strokeWidth: 3,
                    ),
                  ),
                  
                  const SizedBox(height: AppConstants.paddingL),
                  
                  // Status text
                  Text(
                    _initializationStatus,
                    style: AppConstants.bodyStyle.copyWith(
                      color: AppConstants.textSecondary,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return const BottomNavBarPage();
  }
}

/// Settings utility class
class SettingsManager {
  static SettingsManager? _instance;
  static SettingsManager get instance => _instance ??= SettingsManager._();
  
  SettingsManager._();
  
  final Map<String, dynamic> _settingsCache = {};
  
  Future<void> loadSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Azan Settings
      _settingsCache['azan_enabled'] = prefs.getBool('azan_enabled') ?? true;
      _settingsCache['fajr_azan_enabled'] = prefs.getBool('fajr_azan_enabled') ?? true;
      _settingsCache['dhuhr_azan_enabled'] = prefs.getBool('dhuhr_azan_enabled') ?? true;
      _settingsCache['asr_azan_enabled'] = prefs.getBool('asr_azan_enabled') ?? true;
      _settingsCache['maghrib_azan_enabled'] = prefs.getBool('maghrib_azan_enabled') ?? true;
      _settingsCache['isha_azan_enabled'] = prefs.getBool('isha_azan_enabled') ?? true;
      _settingsCache['selected_azan_sound'] = prefs.getString('selected_azan_sound') ?? 'default';
      _settingsCache['azan_volume'] = prefs.getDouble('azan_volume') ?? 0.8;

      // Prayer Notifications
      _settingsCache['prayer_notifications_enabled'] = prefs.getBool('prayer_notifications_enabled') ?? true;
      _settingsCache['prayer_reminder_minutes'] = prefs.getInt('prayer_reminder_minutes') ?? 10;
      _settingsCache['vibration_enabled'] = prefs.getBool('vibration_enabled') ?? true;

      // Daily Wird Settings
      _settingsCache['daily_wird_enabled'] = prefs.getBool('daily_wird_enabled') ?? true;
      _settingsCache['morning_azkar_reminder'] = prefs.getBool('morning_azkar_reminder') ?? true;
      _settingsCache['evening_azkar_reminder'] = prefs.getBool('evening_azkar_reminder') ?? true;

      // App Settings
      _settingsCache['dark_mode_enabled'] = prefs.getBool('dark_mode_enabled') ?? true;
      _settingsCache['selected_language'] = prefs.getString('selected_language') ?? 'Arabic';
      _settingsCache['calculation_method'] = prefs.getString('calculation_method') ?? 'Egypt';

      // Location Settings
      _settingsCache['auto_location_enabled'] = prefs.getBool('auto_location_enabled') ?? true;
      _settingsCache['manual_city'] = prefs.getString('manual_city') ?? 'Cairo';
      
      print('✅ Settings loaded successfully');
    } catch (e) {
      print('❌ Error loading settings: $e');
    }
  }
  
  T getSetting<T>(String key, T defaultValue) {
    return _settingsCache[key] as T? ?? defaultValue;
  }
  
  void updateSetting(String key, dynamic value) {
    _settingsCache[key] = value;
  }
  
  Future<void> clearCache() async {
    _settingsCache.clear();
    await loadSettings();
  }
  
  bool get azanEnabled => getSetting('azan_enabled', true);
  bool get prayerNotificationsEnabled => getSetting('prayer_notifications_enabled', true);
  String get calculationMethod => getSetting('calculation_method', 'Egypt');
  bool get vibrationEnabled => getSetting('vibration_enabled', true);
}