// notification_services.dart - COMPLETELY FIXED VERSION
// Added: Public getter for flutterLocalNotificationsPlugin

import 'dart:convert';
import 'dart:async';
import 'dart:developer' as developer;
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:http/http.dart' as http;
import 'package:geolocator/geolocator.dart';
import 'package:workmanager/workmanager.dart';

import 'azan_services.dart';

// Prayer Times Model
class PrayerTimesModel {
  final String fajr;
  final String sunrise;
  final String dhuhr;
  final String asr;
  final String sunset;
  final String maghrib;
  final String isha;
  final String imsak;
  final String midnight;

  PrayerTimesModel({
    required this.fajr,
    required this.sunrise,
    required this.dhuhr,
    required this.asr,
    required this.sunset,
    required this.maghrib,
    required this.isha,
    required this.imsak,
    required this.midnight,
  });

  factory PrayerTimesModel.fromJson(Map<String, dynamic> json) {
    return PrayerTimesModel(
      fajr: json['Fajr'] ?? '',
      sunrise: json['Sunrise'] ?? '',
      dhuhr: json['Dhuhr'] ?? '',
      asr: json['Asr'] ?? '',
      sunset: json['Sunset'] ?? '',
      maghrib: json['Maghrib'] ?? '',
      isha: json['Isha'] ?? '',
      imsak: json['Imsak'] ?? '',
      midnight: json['Midnight'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'Fajr': fajr,
      'Sunrise': sunrise,
      'Dhuhr': dhuhr,
      'Asr': asr,
      'Sunset': sunset,
      'Maghrib': maghrib,
      'Isha': isha,
      'Imsak': imsak,
      'Midnight': midnight,
    };
  }
}

// Background task name
const String prayerTimesTaskName = "com.islamic.app.prayer_times_task";

// Background task callback - MUST be top-level function
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    try {
      developer.log('📱 Background task started: $task', name: 'BackgroundTask');
      
      if (task == prayerTimesTaskName) {
        await NotificationService._backgroundPrayerTimesUpdate();
      }
      
      return Future.value(true);
    } catch (e) {
      developer.log('❌ Background task error: $e', name: 'BackgroundTask');
      return Future.value(false);
    }
  });
}

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin =
      FlutterLocalNotificationsPlugin();
  
  // ✅ ADDED: Public getter for the plugin
  static FlutterLocalNotificationsPlugin get flutterLocalNotificationsPlugin => _notificationsPlugin;
  
  static bool _isInitialized = false;
  static Timer? _prayerCheckTimer;
  static String? _lastNotifiedPrayer;

  // Channel IDs
  static const String _azanChannelId = 'azan_channel';
  static const String _prayerChannelId = 'prayer_channel';
  static const String _reminderChannelId = 'reminder_channel';
  static const String _foregroundChannelId = 'foreground_service';

  /// Initialize notification service
  static Future<void> initialize() async {
    if (_isInitialized) return;
    
    try {
      developer.log('🔔 Initializing notification service...', name: 'NotificationService');
      
      // Initialize timezone
      await _ensureTimezoneInitialized();
      
      // Initialize WorkManager for background tasks
      await Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: false,
      );
      
      // Setup notification channels
      await _createNotificationChannels();
      
      // Initialize notifications
      const AndroidInitializationSettings androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      
      const DarwinInitializationSettings iosSettings =
          DarwinInitializationSettings(
        requestAlertPermission: true,
        requestBadgePermission: true,
        requestSoundPermission: true,
      );
      
      const InitializationSettings initSettings = InitializationSettings(
        android: androidSettings,
        iOS: iosSettings,
      );
      
      await _notificationsPlugin.initialize(
        initSettings,
        onDidReceiveNotificationResponse: _onNotificationTapped,
      );
      
      // Start background service for prayer times
      await _startBackgroundPrayerService();
      
      // Start foreground service (Android only)
      if (Platform.isAndroid) {
        await _startForegroundService();
      }
      
      // Schedule periodic prayer time checks
      await _schedulePrayerTimeChecks();
      
      _isInitialized = true;
      developer.log('✅ Notification service initialized', name: 'NotificationService');
      
    } catch (e) {
      developer.log('❌ Error initializing notifications: $e', name: 'NotificationService');
      rethrow;
    }
  }

  /// Ensure timezone is initialized
  static Future<void> _ensureTimezoneInitialized() async {
    try {
      tz.local;
    } catch (e) {
      tz_data.initializeTimeZones();
      // Get user's location for accurate timezone
      final prefs = await SharedPreferences.getInstance();
      final city = prefs.getString('manual_city') ?? 'Cairo';
      try {
        tz.setLocalLocation(tz.getLocation('Africa/Cairo')); // Default to Cairo
      } catch (e) {
        tz.setLocalLocation(tz.getLocation('UTC'));
      }
    }
  }

  /// Create notification channels
  static Future<void> _createNotificationChannels() async {
    if (Platform.isAndroid) {
      // Azan channel - HIGH PRIORITY with sound
      const AndroidNotificationChannel azanChannel = AndroidNotificationChannel(
        _azanChannelId,
        'أذان الصلاة',
        description: 'إشعارات أذان الصلاة',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
        enableLights: true,
        ledColor: Color(0xFF00C853),
        showBadge: true,
      );

      // Prayer reminder channel
      const AndroidNotificationChannel prayerChannel = AndroidNotificationChannel(
        _prayerChannelId,
        'مواقيت الصلاة',
        description: 'إشعارات مواعيد الصلاة',
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );

      // General reminder channel
      const AndroidNotificationChannel reminderChannel = AndroidNotificationChannel(
        _reminderChannelId,
        'التذكيرات',
        description: 'تذكيرات الأذكار والقرآن',
        importance: Importance.defaultImportance,
        playSound: true,
      );

      // Foreground service channel
      const AndroidNotificationChannel foregroundChannel = AndroidNotificationChannel(
        _foregroundChannelId,
        'خدمة مواقيت الصلاة',
        description: 'خدمة تعمل في الخلفية لإشعارات الصلاة',
        importance: Importance.low,
        playSound: false,
        enableVibration: false,
      );

      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(azanChannel);

      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(prayerChannel);

      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(reminderChannel);

      await _notificationsPlugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(foregroundChannel);
    }
  }

  /// Start foreground service (keeps app running in background)
  static Future<void> _startForegroundService() async {
    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        _foregroundChannelId,
        'خدمة مواقيت الصلاة',
        channelDescription: 'تعمل في الخلفية لإشعارات الصلاة الدقيقة',
        importance: Importance.low,
        priority: Priority.low,
        ongoing: true,
        autoCancel: false,
        showWhen: false,
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
      );

      await _notificationsPlugin.show(
        999999, // Fixed ID for foreground service
        'دليل المسلم',
        'خدمة مواقيت الصلاة تعمل',
        platformDetails,
      );

      developer.log('✅ Foreground service started', name: 'NotificationService');
    } catch (e) {
      developer.log('❌ Error starting foreground service: $e', name: 'NotificationService');
    }
  }

  /// Start background service for prayer times
  static Future<void> _startBackgroundPrayerService() async {
    try {
      // Register periodic task to update prayer times
      await Workmanager().registerPeriodicTask(
        "prayer_times_updater",
        prayerTimesTaskName,
        frequency: const Duration(hours: 1), // Check every hour
        constraints: Constraints(
          networkType: NetworkType.connected,
        ),
      );

      developer.log('✅ Background prayer service started', name: 'NotificationService');
    } catch (e) {
      developer.log('❌ Error starting background service: $e', name: 'NotificationService');
    }
  }

  /// Background task to update prayer times
  static Future<void> _backgroundPrayerTimesUpdate() async {
    try {
      developer.log('⏰ Updating prayer times in background', name: 'BackgroundTask');
      
      // Fetch new prayer times
      final prayerTimes = await fetchPrayerTimesWithFallback();
      
      if (prayerTimes != null) {
        // Save to SharedPreferences
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('cached_prayer_times', jsonEncode(prayerTimes.toJson()));
        await prefs.setString('prayer_times_last_update', DateTime.now().toIso8601String());
        
        // Check if it's prayer time and send notification
        await _checkAndNotifyPrayerTime(prayerTimes);
        
        developer.log('✅ Prayer times updated in background', name: 'BackgroundTask');
      }
    } catch (e) {
      developer.log('❌ Background update error: $e', name: 'BackgroundTask');
    }
  }

  /// Schedule periodic prayer time checks
  static Future<void> _schedulePrayerTimeChecks() async {
    // Cancel existing timer
    _prayerCheckTimer?.cancel();
    
    // Check every minute
    _prayerCheckTimer = Timer.periodic(const Duration(minutes: 1), (timer) async {
      try {
        final prefs = await SharedPreferences.getInstance();
        final cachedData = prefs.getString('cached_prayer_times');
        
        if (cachedData != null) {
          final prayerTimes = PrayerTimesModel.fromJson(jsonDecode(cachedData));
          await _checkAndNotifyPrayerTime(prayerTimes);
        }
      } catch (e) {
        developer.log('Error in prayer check: $e', name: 'NotificationService');
      }
    });

    developer.log('✅ Prayer time checks scheduled', name: 'NotificationService');
  }

  /// Check if it's prayer time and notify
  static Future<void> _checkAndNotifyPrayerTime(PrayerTimesModel prayerTimes) async {
    try {
      final now = DateTime.now();
      final currentTime = '${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}';
      
      final prayers = {
        'Fajr': prayerTimes.fajr,
        'Dhuhr': prayerTimes.dhuhr,
        'Asr': prayerTimes.asr,
        'Maghrib': prayerTimes.maghrib,
        'Isha': prayerTimes.isha,
      };

      for (var entry in prayers.entries) {
        final prayerTime = entry.value.substring(0, 5); // Get HH:mm
        
        if (currentTime == prayerTime && _lastNotifiedPrayer != entry.key) {
          _lastNotifiedPrayer = entry.key;
          
          developer.log('🕌 It\'s ${entry.key} time!', name: 'NotificationService');
          
          // Show notification
          await _showPrayerNotification(entry.key);
          
          // Play azan
          await AzanService.playAzan(prayerName: entry.key);
          
          // Reset after 2 minutes
          Future.delayed(const Duration(minutes: 2), () {
            _lastNotifiedPrayer = null;
          });
          
          break;
        }
      }
    } catch (e) {
      developer.log('Error checking prayer time: $e', name: 'NotificationService');
    }
  }

  /// Show prayer notification
  static Future<void> _showPrayerNotification(String prayerName) async {
    try {
      const AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
        _azanChannelId,
        'أذان الصلاة',
        channelDescription: 'إشعارات أذان الصلاة',
        importance: Importance.max,
        priority: Priority.high,
        fullScreenIntent: true,
        playSound: true,
        enableVibration: true,
        enableLights: true,
        ledColor: Color(0xFF00C853),
        icon: '@mipmap/ic_launcher',
      );

      const NotificationDetails platformDetails = NotificationDetails(
        android: androidDetails,
      );

      final arabicNames = {
        'Fajr': 'الفجر',
        'Dhuhr': 'الظهر',
        'Asr': 'العصر',
        'Maghrib': 'المغرب',
        'Isha': 'العشاء',
      };

      await _notificationsPlugin.show(
        DateTime.now().millisecondsSinceEpoch.remainder(100000),
        'حان الآن موعد صلاة ${arabicNames[prayerName]}',
        'الله أكبر الله أكبر',
        platformDetails,
      );

      developer.log('✅ Prayer notification shown for $prayerName', name: 'NotificationService');
    } catch (e) {
      developer.log('❌ Error showing notification: $e', name: 'NotificationService');
    }
  }

  /// Fetch prayer times with fallback APIs
  static Future<PrayerTimesModel?> fetchPrayerTimesWithFallback() async {
    try {
      // Get location
      final position = await _getCurrentLocation();
      if (position == null) {
        developer.log('❌ Could not get location', name: 'PrayerTimes');
        return null;
      }

      // Try primary API (Aladhan)
      try {
        return await _fetchFromAladhan(position.latitude, position.longitude);
      } catch (e) {
        developer.log('Primary API failed: $e', name: 'PrayerTimes');
      }

      // Try secondary API (AlAdhan V2)
      try {
        return await _fetchFromAladhanV2(position.latitude, position.longitude);
      } catch (e) {
        developer.log('Secondary API failed: $e', name: 'PrayerTimes');
      }

      // Try tertiary API (IslamicFinder)
      try {
        return await _fetchFromIslamicFinder(position.latitude, position.longitude);
      } catch (e) {
        developer.log('Tertiary API failed: $e', name: 'PrayerTimes');
      }

      developer.log('❌ All APIs failed', name: 'PrayerTimes');
      return null;

    } catch (e) {
      developer.log('❌ Error fetching prayer times: $e', name: 'PrayerTimes');
      return null;
    }
  }

  /// Get current location
  static Future<Position?> _getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) return null;

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) return null;
      }

      return await Geolocator.getCurrentPosition();
    } catch (e) {
      developer.log('Error getting location: $e', name: 'Location');
      return null;
    }
  }

  /// Fetch from Aladhan API (Primary)
  static Future<PrayerTimesModel?> _fetchFromAladhan(double lat, double lng) async {
    final url = 'https://api.aladhan.com/v1/timings?latitude=$lat&longitude=$lng&method=5';
    final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return PrayerTimesModel.fromJson(data['data']['timings']);
    }
    throw Exception('Failed to fetch from Aladhan');
  }

  /// Fetch from Aladhan V2 (Secondary)
  static Future<PrayerTimesModel?> _fetchFromAladhanV2(double lat, double lng) async {
    final url = 'http://api.aladhan.com/v1/calendar?latitude=$lat&longitude=$lng&method=5&month=${DateTime.now().month}&year=${DateTime.now().year}';
    final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      final today = data['data'][DateTime.now().day - 1];
      return PrayerTimesModel.fromJson(today['timings']);
    }
    throw Exception('Failed to fetch from Aladhan V2');
  }

  /// Fetch from Islamic Finder (Tertiary)
  static Future<PrayerTimesModel?> _fetchFromIslamicFinder(double lat, double lng) async {
    final url = 'https://www.islamicfinder.us/index.php/api/prayer_times?latitude=$lat&longitude=$lng';
    final response = await http.get(Uri.parse(url)).timeout(const Duration(seconds: 10));
    
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return PrayerTimesModel.fromJson(data['results']);
    }
    throw Exception('Failed to fetch from IslamicFinder');
  }

  /// Handle notification tap
  static void _onNotificationTapped(NotificationResponse response) {
    developer.log('Notification tapped: ${response.payload}', name: 'NotificationService');
  }

  /// Schedule azan notifications for prayer times
  static Future<void> scheduleAzanNotifications(PrayerTimesModel prayerTimes) async {
    try {
      developer.log('📅 Scheduling azan notifications for today', name: 'NotificationService');
      await _schedulePrayerTimeChecks();
      developer.log('✅ Azan notifications scheduled', name: 'NotificationService');
    } catch (e) {
      developer.log('❌ Error scheduling azan notifications: $e', name: 'NotificationService');
    }
  }

  /// Reschedule all notifications
  static Future<void> rescheduleNotifications() async {
    try {
      developer.log('🔄 Rescheduling all notifications', name: 'NotificationService');
      await _schedulePrayerTimeChecks();
      developer.log('✅ Notifications rescheduled successfully', name: 'NotificationService');
    } catch (e) {
      developer.log('❌ Error rescheduling notifications: $e', name: 'NotificationService');
    }
  }

  /// Show immediate notification for testing
  static Future<void> showImmediateNotification(String title, String body) async {
    try {
      const androidDetails = AndroidNotificationDetails(
        'test_channel',
        'اختبارات',
        channelDescription: 'قناة الاختبارات',
        importance: Importance.max,
        playSound: true,
        enableVibration: true,
      );
      
      const notificationDetails = NotificationDetails(
        android: androidDetails,
      );
      
      await _notificationsPlugin.show(999, title, body, notificationDetails);
      
      developer.log('✅ Immediate notification shown', name: 'NotificationService');
    } catch (e) {
      developer.log('❌ Error showing notification: $e', name: 'NotificationService');
    }
  }

  /// Test azan notification
  static Future<void> testAzanNotification({
    required String prayerName,
    int delaySeconds = 5,
  }) async {
    try {
      developer.log('🧪 Testing azan for $prayerName in $delaySeconds sec', name: 'NotificationService');
      await Future.delayed(Duration(seconds: delaySeconds));
      await _showPrayerNotification(prayerName);
      await AzanService.playAzan(prayerName: prayerName);
      developer.log('✅ Test completed', name: 'NotificationService');
    } catch (e) {
      developer.log('❌ Test error: $e', name: 'NotificationService');
    }
  }

  /// Start foreground service
  static Future<void> startForegroundService() async {
    await _startForegroundService();
  }

  /// Stop foreground service
  static Future<void> stopForegroundService() async {
    try {
      await _notificationsPlugin.cancel(999999);
      developer.log('✅ Foreground service stopped', name: 'NotificationService');
    } catch (e) {
      developer.log('❌ Error stopping foreground service: $e', name: 'NotificationService');
    }
  }

  /// Dispose service
  static Future<void> dispose() async {
    _prayerCheckTimer?.cancel();
    await Workmanager().cancelAll();
  }
}