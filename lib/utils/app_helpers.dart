// app_helpers.dart - Utility helper functions

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

/// Collection of helper functions used throughout the app
class AppHelpers {
  // Private constructor
  AppHelpers._();

  // ==================== DATE & TIME HELPERS ====================
  
  /// Format time to 12-hour format with AM/PM
  static String formatTime12Hour(String time24) {
    try {
      final parts = time24.split(':');
      if (parts.length != 2) return time24;
      
      int hour = int.parse(parts[0]);
      int minute = int.parse(parts[1]);
      
      String period = hour >= 12 ? 'م' : 'ص'; // PM : AM in Arabic
      if (hour > 12) hour -= 12;
      if (hour == 0) hour = 12;
      
      return '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
    } catch (e) {
      return time24;
    }
  }
  
  /// Format time to 24-hour format
  static String formatTime24Hour(String time) {
    try {
      final parts = time.split(':');
      if (parts.length != 2) return time;
      
      return '${parts[0].padLeft(2, '0')}:${parts[1].padLeft(2, '0')}';
    } catch (e) {
      return time;
    }
  }
  
  /// Get time difference in minutes
  static int getTimeDifferenceInMinutes(String time1, String time2) {
    try {
      final parts1 = time1.split(':');
      final parts2 = time2.split(':');
      
      final minutes1 = int.parse(parts1[0]) * 60 + int.parse(parts1[1]);
      final minutes2 = int.parse(parts2[0]) * 60 + int.parse(parts2[1]);
      
      return minutes2 - minutes1;
    } catch (e) {
      return 0;
    }
  }
  
  /// Format duration to readable string (e.g., "2h 30m")
  static String formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    
    if (hours > 0) {
      return '$hoursس $minutesد';
    } else {
      return '$minutesد';
    }
  }
  
  /// Get current time as formatted string
  static String getCurrentTime() {
    return DateFormat('HH:mm').format(DateTime.now());
  }
  
  /// Get current date as formatted string
  static String getCurrentDate() {
    return DateFormat('yyyy-MM-dd').format(DateTime.now());
  }
  
  /// Check if time is between two times
  static bool isTimeBetween(String current, String start, String end) {
    try {
      final currentMinutes = _timeToMinutes(current);
      final startMinutes = _timeToMinutes(start);
      final endMinutes = _timeToMinutes(end);
      
      if (startMinutes <= endMinutes) {
        return currentMinutes >= startMinutes && currentMinutes < endMinutes;
      } else {
        // Handle overnight periods
        return currentMinutes >= startMinutes || currentMinutes < endMinutes;
      }
    } catch (e) {
      return false;
    }
  }
  
  /// Convert time string to minutes since midnight
  static int _timeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }
  
  // ==================== NUMBER HELPERS ====================
  
  /// Convert English numbers to Arabic
  static String toArabicNumbers(dynamic number) {
    const english = ['0', '1', '2', '3', '4', '5', '6', '7', '8', '9'];
    const arabic = ['٠', '١', '٢', '٣', '٤', '٥', '٦', '٧', '٨', '٩'];
    
    String result = number.toString();
    for (int i = 0; i < english.length; i++) {
      result = result.replaceAll(english[i], arabic[i]);
    }
    return result;
  }
  
  /// Format large numbers with separators (e.g., 1,000,000)
  static String formatNumber(int number) {
    return NumberFormat('#,###').format(number);
  }
  
  /// Format percentage
  static String formatPercentage(double value) {
    return '${(value * 100).toStringAsFixed(1)}%';
  }
  
  // ==================== STRING HELPERS ====================
  
  /// Capitalize first letter
  static String capitalizeFirst(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
  
  /// Truncate text with ellipsis
  static String truncate(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }
  
  /// Check if string is empty or null
  static bool isEmpty(String? text) {
    return text == null || text.trim().isEmpty;
  }
  
  // ==================== VALIDATION HELPERS ====================
  
  /// Validate email format
  static bool isValidEmail(String email) {
    return RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(email);
  }
  
  /// Validate phone number (basic)
  static bool isValidPhone(String phone) {
    return RegExp(r'^\+?[\d\s-]{10,}$').hasMatch(phone);
  }
  
  // ==================== STORAGE HELPERS ====================
  
  /// Save data to SharedPreferences
  static Future<bool> saveToStorage(String key, dynamic value) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (value is String) {
        return await prefs.setString(key, value);
      } else if (value is int) {
        return await prefs.setInt(key, value);
      } else if (value is double) {
        return await prefs.setDouble(key, value);
      } else if (value is bool) {
        return await prefs.setBool(key, value);
      } else if (value is List<String>) {
        return await prefs.setStringList(key, value);
      } else {
        // Convert complex objects to JSON
        return await prefs.setString(key, jsonEncode(value));
      }
    } catch (e) {
      debugPrint('Error saving to storage: $e');
      return false;
    }
  }
  
  /// Read data from SharedPreferences
  static Future<T?> readFromStorage<T>(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (T == String) {
        return prefs.getString(key) as T?;
      } else if (T == int) {
        return prefs.getInt(key) as T?;
      } else if (T == double) {
        return prefs.getDouble(key) as T?;
      } else if (T == bool) {
        return prefs.getBool(key) as T?;
      } else {
        final jsonString = prefs.getString(key);
        if (jsonString != null) {
          return jsonDecode(jsonString) as T?;
        }
      }
    } catch (e) {
      debugPrint('Error reading from storage: $e');
    }
    return null;
  }
  
  /// Remove data from SharedPreferences
  static Future<bool> removeFromStorage(String key) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.remove(key);
    } catch (e) {
      debugPrint('Error removing from storage: $e');
      return false;
    }
  }
  
  /// Clear all data from SharedPreferences
  static Future<bool> clearStorage() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      return await prefs.clear();
    } catch (e) {
      debugPrint('Error clearing storage: $e');
      return false;
    }
  }
  
  // ==================== UI HELPERS ====================
  
  /// Show loading dialog
  static void showLoadingDialog(BuildContext context, {String? message}) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => WillPopScope(
        onWillPop: () async => false,
        child: AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Text(message ?? 'جاري التحميل...'),
            ],
          ),
        ),
      ),
    );
  }
  
  /// Hide loading dialog
  static void hideLoadingDialog(BuildContext context) {
    Navigator.of(context, rootNavigator: true).pop();
  }
  
  /// Show error dialog
  static void showErrorDialog(
    BuildContext context,
    String message, {
    VoidCallback? onOk,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('خطأ'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onOk?.call();
            },
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }
  
  /// Show success dialog
  static void showSuccessDialog(
    BuildContext context,
    String message, {
    VoidCallback? onOk,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('نجح'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onOk?.call();
            },
            child: const Text('حسناً'),
          ),
        ],
      ),
    );
  }
  
  /// Show confirmation dialog
  static void showConfirmDialog(
    BuildContext context,
    String message, {
    required VoidCallback onConfirm,
    VoidCallback? onCancel,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('تأكيد'),
        content: Text(message),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onCancel?.call();
            },
            child: const Text('إلغاء'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              onConfirm();
            },
            child: const Text('تأكيد'),
          ),
        ],
      ),
    );
  }
  
  /// Show snackbar
  static void showSnackBar(
    BuildContext context,
    String message, {
    bool isError = false,
    Duration duration = const Duration(seconds: 3),
  }) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : const Color(0xFF00C853),
        duration: duration,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
        margin: const EdgeInsets.all(16),
      ),
    );
  }
  
  // ==================== NETWORK HELPERS ====================
  
  /// Check if error is network related
  static bool isNetworkError(dynamic error) {
    return error.toString().contains('SocketException') ||
        error.toString().contains('Failed host lookup') ||
        error.toString().contains('Network is unreachable');
  }
  
  /// Get user-friendly error message
  static String getErrorMessage(dynamic error) {
    if (isNetworkError(error)) {
      return 'لا يوجد اتصال بالإنترنت';
    }
    return 'حدث خطأ. يرجى المحاولة مرة أخرى';
  }
  
  // ==================== DEVICE HELPERS ====================
  
  /// Get device screen width
  static double getScreenWidth(BuildContext context) {
    return MediaQuery.of(context).size.width;
  }
  
  /// Get device screen height
  static double getScreenHeight(BuildContext context) {
    return MediaQuery.of(context).size.height;
  }
  
  /// Check if device is tablet
  static bool isTablet(BuildContext context) {
    return getScreenWidth(context) > 600;
  }
  
  /// Check if device is in landscape mode
  static bool isLandscape(BuildContext context) {
    return MediaQuery.of(context).orientation == Orientation.landscape;
  }
  
  // ==================== VIBRATION & HAPTIC HELPERS ====================
  
  /// Provide haptic feedback
  static Future<void> hapticFeedback() async {
    // HapticFeedback.lightImpact();
  }
  
  // ==================== MISC HELPERS ====================
  
  /// Generate random ID
  static String generateId() {
    return DateTime.now().millisecondsSinceEpoch.toString();
  }
  
  /// Debounce function calls
  static void debounce(VoidCallback callback, {Duration delay = const Duration(milliseconds: 500)}) {
    Future.delayed(delay, callback);
  }
  
  /// Log debug message
  static void log(String message, {String? tag}) {
    debugPrint('${tag != null ? '[$tag] ' : ''}$message');
  }
}

/// Extension for adding padding easily
extension WidgetPaddingExtension on Widget {
  Widget paddingAll(double value) {
    return Padding(
      padding: EdgeInsets.all(value),
      child: this,
    );
  }
  
  Widget paddingSymmetric({double horizontal = 0, double vertical = 0}) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: horizontal, vertical: vertical),
      child: this,
    );
  }
  
  Widget paddingOnly({
    double left = 0,
    double right = 0,
    double top = 0,
    double bottom = 0,
  }) {
    return Padding(
      padding: EdgeInsets.only(
        left: left,
        right: right,
        top: top,
        bottom: bottom,
      ),
      child: this,
    );
  }
}

/// Extension for adding centered widget
extension WidgetCenterExtension on Widget {
  Widget get centered => Center(child: this);
}

/// Extension for adding expanded widget
extension WidgetExpandedExtension on Widget {
  Widget get expanded => Expanded(child: this);
}
