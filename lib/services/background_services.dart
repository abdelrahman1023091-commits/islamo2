// background_service.dart - COMPLETELY FIXED VERSION
// Fixed: zonedSchedule method call - removed UILocalNotificationDateInterpretation

import 'package:workmanager/workmanager.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:developer' as developer;
import 'package:geolocator/geolocator.dart';
import '../services/azan_services.dart';
import '../services/notification_services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

/// Background service for managing prayer times and azans 24/7
class BackgroundService {
  static const String taskUpdatePrayerTimes = 'updatePrayerTimes';
  static const String taskPlayAzan = 'playAzan';
  static const String taskDailyMidnightUpdate = 'dailyMidnightUpdate';
  
  /// Initialize background service
  static Future<void> initialize() async {
    try {
      await Workmanager().initialize(
        callbackDispatcher,
        isInDebugMode: false,
      );
      
      developer.log('✅ Background service initialized', name: 'BackgroundService');
      
      // Schedule daily midnight update
      await scheduleDailyPrayerUpdate();
      
      // Update prayer times immediately if needed
      await checkAndUpdatePrayerTimes();
      
    } catch (e) {
      developer.log('❌ Error initializing background service: $e', name: 'BackgroundService');
    }
  }
  
  /// Schedule daily prayer time update at midnight
  static Future<void> scheduleDailyPrayerUpdate() async {
    try {
      await Workmanager().registerPeriodicTask(
        'daily-prayer-update',
        taskDailyMidnightUpdate,
        frequency: const Duration(hours: 12),
        initialDelay: _getDelayUntilMidnight(),
        constraints: Constraints(
          networkType: NetworkType.connected,
        ),
      );
      
      developer.log('✅ Daily prayer update scheduled', name: 'BackgroundService');
    } catch (e) {
      developer.log('❌ Error scheduling daily update: $e', name: 'BackgroundService');
    }
  }
  
  /// Get delay until next midnight
  static Duration _getDelayUntilMidnight() {
    final now = DateTime.now();
    final tomorrow = DateTime(now.year, now.month, now.day + 1);
    return tomorrow.difference(now);
  }
  
  /// Check if prayer times need update and update if necessary
  static Future<void> checkAndUpdatePrayerTimes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final lastUpdate = prefs.getString('last_prayer_update');
      
      final now = DateTime.now();
      bool needsUpdate = false;
      
      if (lastUpdate == null) {
        needsUpdate = true;
      } else {
        final lastUpdateDate = DateTime.parse(lastUpdate);
        if (now.day != lastUpdateDate.day || 
            now.month != lastUpdateDate.month || 
            now.year != lastUpdateDate.year) {
          needsUpdate = true;
        }
      }
      
      if (needsUpdate) {
        developer.log('🔄 Prayer times need update', name: 'BackgroundService');
        await updatePrayerTimesAndScheduleAzans();
      } else {
        developer.log('✅ Prayer times are up to date', name: 'BackgroundService');
      }
    } catch (e) {
      developer.log('❌ Error checking prayer times: $e', name: 'BackgroundService');
    }
  }
  
  /// Fetch and cache prayer times, then schedule azans
  static Future<void> updatePrayerTimesAndScheduleAzans() async {
    try {
      developer.log('📡 Fetching prayer times...', name: 'BackgroundService');
      
      // Get location
      Position? position;
      try {
        position = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 10),
        );
      } catch (e) {
        developer.log('Using cached/default location', name: 'BackgroundService');
      }
      
      // Fetch prayer times
      final prefs = await SharedPreferences.getInstance();
      Map<String, dynamic> prayerData;
      
      if (position != null) {
        prayerData = await _fetchPrayerTimesByCoordinates(
          position.latitude,
          position.longitude,
        );
      } else {
        final city = prefs.getString('manual_city') ?? 'Cairo';
        prayerData = await _fetchPrayerTimesByCity(city);
      }
      
      // Cache prayer times
      await prefs.setString('prayer_times_cache', json.encode(prayerData));
      await prefs.setString('last_prayer_update', DateTime.now().toIso8601String());
      
      developer.log('✅ Prayer times updated and cached', name: 'BackgroundService');
      
      // Schedule azans for today
      await _scheduleAzansForToday(prayerData);
      
    } catch (e) {
      developer.log('❌ Error updating prayer times: $e', name: 'BackgroundService');
    }
  }
  
  /// Fetch prayer times by coordinates
  static Future<Map<String, dynamic>> _fetchPrayerTimesByCoordinates(
    double lat,
    double lon,
  ) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://api.aladhan.com/v1/timings?latitude=$lat&longitude=$lon&method=5',
        ),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data']['timings'];
      }
      throw Exception('Failed to fetch prayer times');
    } catch (e) {
      developer.log('Error fetching by coordinates: $e', name: 'BackgroundService');
      rethrow;
    }
  }
  
  /// Fetch prayer times by city
  static Future<Map<String, dynamic>> _fetchPrayerTimesByCity(String city) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://api.aladhan.com/v1/timingsByCity?city=$city&country=&method=5',
        ),
      ).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['data']['timings'];
      }
      throw Exception('Failed to fetch prayer times');
    } catch (e) {
      developer.log('Error fetching by city: $e', name: 'BackgroundService');
      rethrow;
    }
  }
  
  /// Schedule azans for today's prayers
  static Future<void> _scheduleAzansForToday(Map<String, dynamic> timings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final azanEnabled = prefs.getBool('azan_enabled') ?? true;
      
      if (!azanEnabled) {
        developer.log('Azan disabled, skipping scheduling', name: 'BackgroundService');
        return;
      }
      
      final now = DateTime.now();
      final prayers = ['Fajr', 'Dhuhr', 'Asr', 'Maghrib', 'Isha'];
      
      for (String prayer in prayers) {
        final prayerKey = prayer.toLowerCase();
        final enabled = prefs.getBool('${prayerKey}_azan_enabled') ?? true;
        
        if (!enabled) continue;
        
        final timeStr = timings[prayer];
        if (timeStr == null) continue;
        
        // Parse time
        final parts = timeStr.toString().split(':');
        if (parts.length < 2) continue;
        
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);
        
        if (hour == null || minute == null) continue;
        
        final prayerTime = DateTime(now.year, now.month, now.day, hour, minute);
        
        // Only schedule if time hasn't passed yet
        if (prayerTime.isAfter(now)) {
          await _scheduleAzanNotification(prayer, prayerTime);
        }
      }
      
      developer.log('✅ Azans scheduled for today', name: 'BackgroundService');
    } catch (e) {
      developer.log('❌ Error scheduling azans: $e', name: 'BackgroundService');
    }
  }
  
  /// Schedule notification for azan at specific time - COMPLETELY FIXED
  static Future<void> _scheduleAzanNotification(String prayer, DateTime time) async {
    try {
      final notificationId = _getNotificationId(prayer);
      
      // Convert DateTime to TZDateTime
      final tz.TZDateTime scheduledDate = tz.TZDateTime.from(time, tz.local);
      
      // ✅ FIXED: Removed uiLocalNotificationDateInterpretation parameter
      await NotificationService.flutterLocalNotificationsPlugin.zonedSchedule(
        notificationId,
        'حان وقت $prayer',
        'حان الآن موعد صلاة $prayer',
        scheduledDate,
        const NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_channel',
            'Prayer Times',
            channelDescription: 'Notifications for prayer times',
            importance: Importance.max,
            priority: Priority.high,
            enableVibration: true,
            playSound: true,
          ),
          iOS: DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      );
      
      developer.log('📅 Scheduled $prayer at ${time.hour}:${time.minute}', 
          name: 'BackgroundService');
    } catch (e) {
      developer.log('Error scheduling $prayer notification: $e', name: 'BackgroundService');
    }
  }
  
  /// Get unique notification ID for prayer
  static int _getNotificationId(String prayer) {
    switch (prayer.toLowerCase()) {
      case 'fajr':
        return 1001;
      case 'dhuhr':
        return 1002;
      case 'asr':
        return 1003;
      case 'maghrib':
        return 1004;
      case 'isha':
        return 1005;
      default:
        return 1000;
    }
  }
  
  /// Cancel all scheduled azans
  static Future<void> cancelAllAzans() async {
    try {
      await Workmanager().cancelAll();
      developer.log('✅ All azans cancelled', name: 'BackgroundService');
    } catch (e) {
      developer.log('❌ Error cancelling azans: $e', name: 'BackgroundService');
    }
  }
  
  /// Get cached prayer times
  static Future<Map<String, dynamic>?> getCachedPrayerTimes() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cached = prefs.getString('prayer_times_cache');
      
      if (cached != null) {
        return json.decode(cached);
      }
      return null;
    } catch (e) {
      developer.log('Error getting cached times: $e', name: 'BackgroundService');
      return null;
    }
  }
}

/// Background task callback dispatcher
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    developer.log('🔄 Background task started: $task', name: 'BackgroundDispatcher');
    
    try {
      switch (task) {
        case BackgroundService.taskDailyMidnightUpdate:
          await BackgroundService.updatePrayerTimesAndScheduleAzans();
          break;
          
        case BackgroundService.taskUpdatePrayerTimes:
          await BackgroundService.checkAndUpdatePrayerTimes();
          break;
          
        case BackgroundService.taskPlayAzan:
          final prayerName = inputData?['prayer'] as String?;
          if (prayerName != null) {
            await AzanService.playAzan(prayerName: prayerName);
          }
          break;
          
        default:
          developer.log('Unknown task: $task', name: 'BackgroundDispatcher');
      }
      
      developer.log('✅ Background task completed: $task', name: 'BackgroundDispatcher');
      return Future.value(true);
      
    } catch (e) {
      developer.log('❌ Background task error: $e', name: 'BackgroundDispatcher');
      return Future.value(false);
    }
  });
}