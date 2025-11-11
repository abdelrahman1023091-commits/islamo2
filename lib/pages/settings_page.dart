// settings_page.dart
// Fixed version with proper integration
// ignore_for_file: use_build_context_synchronously

import 'package:daleel_elmouslim/services/notification_services.dart';
import 'package:daleel_elmouslim/services/azan_services.dart';
import 'package:daleel_elmouslim/main.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:permission_handler/permission_handler.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  // Azan Settings
  bool azanEnabled = true;
  bool fajrAzanEnabled = true;
  bool dhuhrAzanEnabled = true;
  bool asrAzanEnabled = true;
  bool maghribAzanEnabled = true;
  bool ishaAzanEnabled = true;
  String selectedAzanSound = 'default';
  double azanVolume = 0.8;

  // Prayer Notifications
  bool prayerNotificationsEnabled = true;
  int prayerReminderMinutes = 10;
  bool vibrationEnabled = true;

  // Daily Wird (الورد اليومي) Settings
  bool dailyWirdEnabled = true;
  String wirdReminderTime = '09:00';
  bool morningAzkarReminder = true;
  bool eveningAzkarReminder = true;
  String morningAzkarTime = '07:00';
  String eveningAzkarTime = '18:00';

  // Istighfar (استغفار) Settings
  bool istighfarReminderEnabled = true;
  int istighfarIntervalHours = 2;
  int dailyIstighfarTarget = 100;

  // Quran Settings
  bool quranReminderEnabled = true;
  String quranReminderTime = '20:00';
  int dailyQuranPages = 2;

  // App Settings
  bool darkModeEnabled = true;
  String selectedLanguage = 'Arabic';
  bool hijriCalendarEnabled = true;
  String calculationMethod = 'Egypt';

  // Location Settings
  bool autoLocationEnabled = true;
  String manualCity = 'Cairo';

  // Advanced Settings
  bool foregroundServiceEnabled = false;

  final List<int> reminderOptions = [5, 10, 15, 20, 30];
  final List<int> istighfarIntervals = [1, 2, 3, 4, 6];
  final List<String> languages = ['Arabic', 'English', 'اردو'];
  final List<String> calculationMethods = [
    'Egypt',
    'Makkah',
    'Karachi',
    'Tehran',
    'Jafari'
  ];

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _initializeServices();
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _initializeServices() async {
    try {
      await NotificationService.initialize();
      await AzanService.initialize();
      print('✅ All services initialized in settings page');
    } catch (e) {
      print('❌ Error initializing services in settings: $e');
      if (mounted) {
        _showErrorMessage('خطأ في تهيئة الخدمات');
      }
    }
  }

  Future<void> _loadSettings() async {
    if (!mounted) return;
    
    setState(() => _isLoading = true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      
      if (!mounted) return;
      
      setState(() {
        // Azan Settings
        azanEnabled = prefs.getBool('azan_enabled') ?? true;
        fajrAzanEnabled = prefs.getBool('fajr_azan_enabled') ?? true;
        dhuhrAzanEnabled = prefs.getBool('dhuhr_azan_enabled') ?? true;
        asrAzanEnabled = prefs.getBool('asr_azan_enabled') ?? true;
        maghribAzanEnabled = prefs.getBool('maghrib_azan_enabled') ?? true;
        ishaAzanEnabled = prefs.getBool('isha_azan_enabled') ?? true;
        selectedAzanSound = prefs.getString('selected_azan_sound') ?? 'default';
        azanVolume = prefs.getDouble('azan_volume') ?? 0.8;

        // Prayer Notifications
        prayerNotificationsEnabled = prefs.getBool('prayer_notifications_enabled') ?? true;
        prayerReminderMinutes = prefs.getInt('prayer_reminder_minutes') ?? 10;
        vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;

        // Daily Wird Settings
        dailyWirdEnabled = prefs.getBool('daily_wird_enabled') ?? true;
        wirdReminderTime = prefs.getString('wird_reminder_time') ?? '09:00';
        morningAzkarReminder = prefs.getBool('morning_azkar_reminder') ?? true;
        eveningAzkarReminder = prefs.getBool('evening_azkar_reminder') ?? true;
        morningAzkarTime = prefs.getString('morning_azkar_time') ?? '07:00';
        eveningAzkarTime = prefs.getString('evening_azkar_time') ?? '18:00';

        // Istighfar Settings
        istighfarReminderEnabled = prefs.getBool('istighfar_reminder_enabled') ?? true;
        istighfarIntervalHours = prefs.getInt('istighfar_interval_hours') ?? 2;
        dailyIstighfarTarget = prefs.getInt('daily_istighfar_target') ?? 100;

        // Quran Settings
        quranReminderEnabled = prefs.getBool('quran_reminder_enabled') ?? true;
        quranReminderTime = prefs.getString('quran_reminder_time') ?? '20:00';
        dailyQuranPages = prefs.getInt('daily_quran_pages') ?? 2;

        // App Settings
        darkModeEnabled = prefs.getBool('dark_mode_enabled') ?? true;
        selectedLanguage = prefs.getString('selected_language') ?? 'Arabic';
        hijriCalendarEnabled = prefs.getBool('hijri_calendar_enabled') ?? true;
        calculationMethod = prefs.getString('calculation_method') ?? 'Egypt';

        // Location Settings
        autoLocationEnabled = prefs.getBool('auto_location_enabled') ?? true;
        manualCity = prefs.getString('manual_city') ?? 'Cairo';

        // Advanced Settings
        foregroundServiceEnabled = prefs.getBool('foreground_service_enabled') ?? false;
      });
    } catch (e) {
      print('Error loading settings: $e');
      if (mounted) {
        _showErrorMessage('خطأ في تحميل الإعدادات');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _saveSettings() async {
    if (!mounted) return;
    
    setState(() => _isLoading = true);
    
    try {
      final prefs = await SharedPreferences.getInstance();
      
      // Save all settings with proper error handling
      final futures = <Future>[
        // Azan Settings
        prefs.setBool('azan_enabled', azanEnabled),
        prefs.setBool('fajr_azan_enabled', fajrAzanEnabled),
        prefs.setBool('dhuhr_azan_enabled', dhuhrAzanEnabled),
        prefs.setBool('asr_azan_enabled', asrAzanEnabled),
        prefs.setBool('maghrib_azan_enabled', maghribAzanEnabled),
        prefs.setBool('isha_azan_enabled', ishaAzanEnabled),
        prefs.setString('selected_azan_sound', selectedAzanSound),
        prefs.setDouble('azan_volume', azanVolume),

        // Prayer Notifications
        prefs.setBool('prayer_notifications_enabled', prayerNotificationsEnabled),
        prefs.setInt('prayer_reminder_minutes', prayerReminderMinutes),
        prefs.setBool('vibration_enabled', vibrationEnabled),

        // Daily Wird Settings
        prefs.setBool('daily_wird_enabled', dailyWirdEnabled),
        prefs.setString('wird_reminder_time', wirdReminderTime),
        prefs.setBool('morning_azkar_reminder', morningAzkarReminder),
        prefs.setBool('evening_azkar_reminder', eveningAzkarReminder),
        prefs.setString('morning_azkar_time', morningAzkarTime),
        prefs.setString('evening_azkar_time', eveningAzkarTime),

        // Istighfar Settings
        prefs.setBool('istighfar_reminder_enabled', istighfarReminderEnabled),
        prefs.setInt('istighfar_interval_hours', istighfarIntervalHours),
        prefs.setInt('daily_istighfar_target', dailyIstighfarTarget),

        // Quran Settings
        prefs.setBool('quran_reminder_enabled', quranReminderEnabled),
        prefs.setString('quran_reminder_time', quranReminderTime),
        prefs.setInt('daily_quran_pages', dailyQuranPages),

        // App Settings
        prefs.setBool('dark_mode_enabled', darkModeEnabled),
        prefs.setString('selected_language', selectedLanguage),
        prefs.setBool('hijri_calendar_enabled', hijriCalendarEnabled),
        prefs.setString('calculation_method', calculationMethod),

        // Location Settings
        prefs.setBool('auto_location_enabled', autoLocationEnabled),
        prefs.setString('manual_city', manualCity),

        // Advanced Settings
        prefs.setBool('foreground_service_enabled', foregroundServiceEnabled),
      ];
      
      await Future.wait(futures);

      // Update settings manager cache if available
      try {
         SettingsManager.instance.clearCache();
        await SettingsManager.instance.loadSettings();
      } catch (e) {
        print('Warning: SettingsManager not available: $e');
      }

      // Apply settings changes to services
      await _applySettingsChanges();
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('تم حفظ الإعدادات بنجاح'),
            backgroundColor: Color(0xFF00C853),
          ),
        );
      }
      
      print('✅ Settings saved successfully');
    } catch (e) {
      print('❌ Error saving settings: $e');
      if (mounted) {
        _showErrorMessage('خطأ في حفظ الإعدادات: ${e.toString()}');
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  // Apply settings changes to services
  Future<void> _applySettingsChanges() async {
    try {
      // Update azan volume
      await AzanService.setVolume(azanVolume);
      
      // Reschedule notifications after saving settings
      await NotificationService.rescheduleNotifications();
      
      print('✅ Settings changes applied to services');
    } catch (e) {
      print('Warning: Failed to apply some settings changes: $e');
    }
  }

  void _showErrorMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _showSuccessMessage(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: const Color(0xFF00C853),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0D1B2A),
        elevation: 0,
        title: const Text(
          'الإعدادات',
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00C853)),
                ),
              ),
            )
          else
            IconButton(
              icon: const Icon(Icons.save, color: Color(0xFF00C853)),
              onPressed: _saveSettings,
            ),
        ],
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF00C853)),
              ),
            )
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildSectionHeader('إعدادات الأذان', FlutterIslamicIcons.mosque),
                _buildAzanSettings(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('تنبيهات الصلاة', Icons.notifications_active),
                _buildPrayerNotificationSettings(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('الورد اليومي والأذكار', FlutterIslamicIcons.tasbih),
                _buildWirdSettings(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('الاستغفار', FlutterIslamicIcons.prayer),
                _buildIstighfarSettings(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('القرآن الكريم', FlutterIslamicIcons.quran),
                _buildQuranSettings(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('إعدادات التطبيق', Icons.settings),
                _buildAppSettings(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('الموقع', Icons.location_on),
                _buildLocationSettings(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('الصلاحيات', Icons.security),
                _buildPermissionsSection(),
                const SizedBox(height: 24),
                
                _buildSectionHeader('اختبارات متقدمة', Icons.bug_report),
                _buildTestSection(),
                const SizedBox(height: 32),
              ],
            ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Container(
            width: 4,
            height: 24,
            decoration: BoxDecoration(
              color: const Color(0xFF00C853),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 12),
          Icon(icon, color: const Color(0xFF00C853), size: 20),
          const SizedBox(width: 8),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF00C853),
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsContainer(List<Widget> children) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A2332),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: Colors.white.withOpacity(0.1),
        ),
      ),
      child: Column(
        children: children,
      ),
    );
  }

  Widget _buildSwitchTile({
    required String title,
    String? subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            )
          : null,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: const Color(0xFF00C853),
        activeTrackColor: const Color(0xFF00C853).withOpacity(0.3),
        inactiveThumbColor: Colors.grey,
        inactiveTrackColor: Colors.grey.withOpacity(0.3),
      ),
    );
  }

  Widget _buildDropdownTile<T>({
    required String title,
    required T value,
    required List<T> items,
    required ValueChanged<T?> onChanged,
    required String Function(T) itemBuilder,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: DropdownButton<T>(
        value: value,
        onChanged: onChanged,
        dropdownColor: const Color(0xFF1A2332),
        style: const TextStyle(color: Colors.white),
        underline: Container(),
        items: items.map((item) {
          return DropdownMenuItem<T>(
            value: item,
            child: Text(
              itemBuilder(item),
              style: const TextStyle(color: Colors.white),
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSliderTile({
    required String title,
    required double value,
    required double min,
    required double max,
    required int divisions,
    required ValueChanged<double> onChanged,
    required String Function(double) labelBuilder,
  }) {
    return Column(
      children: [
        ListTile(
          title: Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w500,
            ),
          ),
          trailing: Text(
            labelBuilder(value),
            style: const TextStyle(
              color: Color(0xFF00C853),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: SliderTheme(
            data: SliderTheme.of(context).copyWith(
              activeTrackColor: const Color(0xFF00C853),
              inactiveTrackColor: Colors.white24,
              thumbColor: const Color(0xFF00C853),
              overlayColor: const Color(0xFF00C853).withOpacity(0.2),
            ),
            child: Slider(
              value: value,
              min: min,
              max: max,
              divisions: divisions,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTimeTile({
    required String title,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: GestureDetector(
        onTap: () async {
          try {
            final timeParts = value.split(':');
            if (timeParts.length != 2) {
              throw const FormatException('Invalid time format');
            }
            
            final hour = int.tryParse(timeParts[0]);
            final minute = int.tryParse(timeParts[1]);
            
            if (hour == null || minute == null || hour < 0 || hour > 23 || minute < 0 || minute > 59) {
              throw const FormatException('Invalid time values');
            }
            
            final time = await showTimePicker(
              context: context,
              initialTime: TimeOfDay(hour: hour, minute: minute),
              builder: (context, child) {
                return Theme(
                  data: Theme.of(context).copyWith(
                    colorScheme: const ColorScheme.dark(
                      primary: Color(0xFF00C853),
                      onPrimary: Colors.white,
                      surface: Color(0xFF1A2332),
                      onSurface: Colors.white,
                    ),
                  ),
                  child: child!,
                );
              },
            );
            
            if (time != null) {
              final timeString = '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
              onChanged(timeString);
            }
          } catch (e) {
            print('Error in time picker: $e');
            if (mounted) {
              _showErrorMessage('خطأ في اختيار الوقت');
            }
          }
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF00C853).withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: const Color(0xFF00C853).withOpacity(0.3),
            ),
          ),
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF00C853),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNumberTile({
    required String title,
    String? subtitle,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
              ),
            )
          : null,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          IconButton(
            onPressed: value > 1 ? () => onChanged(value - 1) : null,
            icon: const Icon(Icons.remove, color: Colors.white54),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFF00C853).withOpacity(0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: const Color(0xFF00C853).withOpacity(0.3),
              ),
            ),
            child: Text(
              value.toString(),
              style: const TextStyle(
                color: Color(0xFF00C853),
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          IconButton(
            onPressed: () => onChanged(value + 1),
            icon: const Icon(Icons.add, color: Colors.white54),
          ),
        ],
      ),
    );
  }

  Widget _buildTextTile({
    required String title,
    required String value,
    required ValueChanged<String> onChanged,
  }) {
    return ListTile(
      title: Text(
        title,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w500,
        ),
      ),
      trailing: GestureDetector(
        onTap: () {
          _showTextInputDialog(title, value, onChanged);
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: const Color(0xFF00C853).withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: const Color(0xFF00C853).withOpacity(0.3),
            ),
          ),
          child: Text(
            value,
            style: const TextStyle(
              color: Color(0xFF00C853),
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildAzanSettings() {
    return _buildSettingsContainer([
      _buildSwitchTile(
        title: 'تفعيل الأذان',
        subtitle: 'تشغيل الأذان عند دخول وقت الصلاة',
        value: azanEnabled,
        onChanged: (value) => setState(() => azanEnabled = value),
      ),
      if (azanEnabled) ...[
        const Divider(color: Colors.white24),
        _buildSwitchTile(
          title: 'أذان الفجر',
          value: fajrAzanEnabled,
          onChanged: (value) => setState(() => fajrAzanEnabled = value),
        ),
        _buildSwitchTile(
          title: 'أذان الظهر',
          value: dhuhrAzanEnabled,
          onChanged: (value) => setState(() => dhuhrAzanEnabled = value),
        ),
        _buildSwitchTile(
          title: 'أذان العصر',
          value: asrAzanEnabled,
          onChanged: (value) => setState(() => asrAzanEnabled = value),
        ),
        _buildSwitchTile(
          title: 'أذان المغرب',
          value: maghribAzanEnabled,
          onChanged: (value) => setState(() => maghribAzanEnabled = value),
        ),
        _buildSwitchTile(
          title: 'أذان العشاء',
          value: ishaAzanEnabled,
          onChanged: (value) => setState(() => ishaAzanEnabled = value),
        ),
        const Divider(color: Colors.white24),
        _buildDropdownTile<String>(
          title: 'صوت الأذان',
          value: selectedAzanSound,
          items: AzanService.getAvailableAzanSounds().map((sound) => sound['id'] ?? 'default').toList(),
          onChanged: (value) {
            if (value != null) {
              setState(() => selectedAzanSound = value);
            }
          },
          itemBuilder: (item) => AzanService.getAzanSoundDisplayName(item),
        ),
        const SizedBox(height: 8),
        // Test button for selected azan sound
      Padding(
  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
  child: SizedBox(
    width: double.infinity,
    child: ElevatedButton.icon(
      onPressed: () async {
        setState(() => _isLoading = true);
        try {
          // FIXED method call - testPlayAzan only takes soundName parameter
          await AzanService.testPlayAzan(selectedAzanSound);
          _showSuccessMessage('تم تشغيل اختبار الأذان - ${AzanService.getAzanSoundDisplayName(selectedAzanSound)}');
        } catch (e) {
          print('Error testing azan sound: $e');
          _showErrorMessage('خطأ في تشغيل الأذان: ${e.toString()}');
        } finally {
          setState(() => _isLoading = false);
        }
      },
      icon: const Icon(Icons.play_arrow, color: Colors.white),
      label: Text('اختبار صوت ${AzanService.getAzanSoundDisplayName(selectedAzanSound)}'),
      style: ElevatedButton.styleFrom(
        backgroundColor: const Color(0xFF00C853),
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
    ),
  ),
),
        _buildSliderTile(
          title: 'مستوى الصوت',
          value: azanVolume,
          min: 0.0,
          max: 1.0,
          divisions: 10,
          onChanged: (value) => setState(() => azanVolume = value),
          labelBuilder: (value) => '${(value * 100).round()}%',
        ),
      ],
    ]);
  }

  Widget _buildPrayerNotificationSettings() {
    return _buildSettingsContainer([
      _buildSwitchTile(
        title: 'تنبيهات الصلاة',
        subtitle: 'إرسال تنبيهات قبل موعد الصلاة',
        value: prayerNotificationsEnabled,
        onChanged: (value) => setState(() => prayerNotificationsEnabled = value),
      ),
      if (prayerNotificationsEnabled) ...[
        const Divider(color: Colors.white24),
        _buildDropdownTile<int>(
          title: 'وقت التذكير (بالدقائق)',
          value: prayerReminderMinutes,
          items: reminderOptions,
          onChanged: (value) {
            if (value != null) {
              setState(() => prayerReminderMinutes = value);
            }
          },
          itemBuilder: (item) => '$item دقيقة',
        ),
        _buildSwitchTile(
          title: 'الاهتزاز',
          subtitle: 'تفعيل الاهتزاز مع التنبيهات',
          value: vibrationEnabled,
          onChanged: (value) => setState(() => vibrationEnabled = value),
        ),
      ],
    ]);
  }

  Widget _buildWirdSettings() {
    return _buildSettingsContainer([
      _buildSwitchTile(
        title: 'الورد اليومي',
        subtitle: 'تذكير بالورد اليومي',
        value: dailyWirdEnabled,
        onChanged: (value) => setState(() => dailyWirdEnabled = value),
      ),
      if (dailyWirdEnabled) ...[
        const Divider(color: Colors.white24),
        _buildTimeTile(
          title: 'وقت تذكير الورد',
          value: wirdReminderTime,
          onChanged: (value) => setState(() => wirdReminderTime = value),
        ),
      ],
      const Divider(color: Colors.white24),
      _buildSwitchTile(
        title: 'أذكار الصباح',
        value: morningAzkarReminder,
        onChanged: (value) => setState(() => morningAzkarReminder = value),
      ),
      if (morningAzkarReminder)
        _buildTimeTile(
          title: 'وقت أذكار الصباح',
          value: morningAzkarTime,
          onChanged: (value) => setState(() => morningAzkarTime = value),
        ),
      _buildSwitchTile(
        title: 'أذكار المساء',
        value: eveningAzkarReminder,
        onChanged: (value) => setState(() => eveningAzkarReminder = value),
      ),
      if (eveningAzkarReminder)
        _buildTimeTile(
          title: 'وقت أذكار المساء',
          value: eveningAzkarTime,
          onChanged: (value) => setState(() => eveningAzkarTime = value),
        ),
    ]);
  }

  Widget _buildIstighfarSettings() {
    return _buildSettingsContainer([
      _buildSwitchTile(
        title: 'تذكير الاستغفار',
        subtitle: 'تذكير دوري بالاستغفار',
        value: istighfarReminderEnabled,
        onChanged: (value) => setState(() => istighfarReminderEnabled = value),
      ),
      if (istighfarReminderEnabled) ...[
        const Divider(color: Colors.white24),
        _buildDropdownTile<int>(
          title: 'فترة التذكير (بالساعات)',
          value: istighfarIntervalHours,
          items: istighfarIntervals,
          onChanged: (value) {
            if (value != null) {
              setState(() => istighfarIntervalHours = value);
            }
          },
          itemBuilder: (item) => '$item ساعة',
        ),
        _buildNumberTile(
          title: 'الهدف اليومي',
          subtitle: 'عدد مرات الاستغفار في اليوم',
          value: dailyIstighfarTarget,
          onChanged: (value) => setState(() => dailyIstighfarTarget = value),
        ),
      ],
    ]);
  }

  Widget _buildQuranSettings() {
    return _buildSettingsContainer([
      _buildSwitchTile(
        title: 'تذكير القرآن',
        subtitle: 'تذكير يومي بتلاوة القرآن',
        value: quranReminderEnabled,
        onChanged: (value) => setState(() => quranReminderEnabled = value),
      ),
      if (quranReminderEnabled) ...[
        const Divider(color: Colors.white24),
        _buildTimeTile(
          title: 'وقت تذكير القرآن',
          value: quranReminderTime,
          onChanged: (value) => setState(() => quranReminderTime = value),
        ),
        _buildNumberTile(
          title: 'عدد الصفحات اليومية',
          value: dailyQuranPages,
          onChanged: (value) => setState(() => dailyQuranPages = value),
        ),
      ],
    ]);
  }

  Widget _buildAppSettings() {
    return _buildSettingsContainer([
      _buildSwitchTile(
        title: 'الوضع الليلي',
        value: darkModeEnabled,
        onChanged: (value) => setState(() => darkModeEnabled = value),
      ),
      const Divider(color: Colors.white24),
      _buildDropdownTile<String>(
        title: 'اللغة',
        value: selectedLanguage,
        items: languages,
        onChanged: (value) {
          if (value != null) {
            setState(() => selectedLanguage = value);
          }
        },
        itemBuilder: (item) => item,
      ),
      _buildSwitchTile(
        title: 'التقويم الهجري',
        value: hijriCalendarEnabled,
        onChanged: (value) => setState(() => hijriCalendarEnabled = value),
      ),
      const Divider(color: Colors.white24),
      _buildDropdownTile<String>(
        title: 'طريقة الحساب',
        value: calculationMethod,
        items: calculationMethods,
        onChanged: (value) {
          if (value != null) {
            setState(() => calculationMethod = value);
          }
        },
        itemBuilder: (item) => item,
      ),
    ]);
  }

  Widget _buildLocationSettings() {
    return _buildSettingsContainer([
      _buildSwitchTile(
        title: 'الموقع التلقائي',
        subtitle: 'استخدام GPS لتحديد الموقع',
        value: autoLocationEnabled,
        onChanged: (value) => setState(() => autoLocationEnabled = value),
      ),
      if (!autoLocationEnabled) ...[
        const Divider(color: Colors.white24),
        _buildTextTile(
          title: 'المدينة اليدوية',
          value: manualCity,
          onChanged: (value) => setState(() => manualCity = value),
        ),
      ],
    ]);
  }

  Widget _buildPermissionsSection() {
    return _buildSettingsContainer([
      ListTile(
        title: const Text(
          'فحص الصلاحيات',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: ElevatedButton(
          onPressed: _checkPermissions,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00C853),
            foregroundColor: Colors.white,
          ),
          child: const Text('فحص'),
        ),
      ),
      const Divider(color: Colors.white24),
      _buildSwitchTile(
        title: 'خدمة المقدمة',
        subtitle: 'تحسين موثوقية التنبيهات (يستهلك بطارية أكثر)',
        value: foregroundServiceEnabled,
        onChanged: _toggleForegroundService,
      ),
    ]);
  }

  Widget _buildTestSection() {
    return _buildSettingsContainer([
      ListTile(
        title: const Text(
          'اختبار النظام الكامل',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: ElevatedButton(
          onPressed: _testCompleteAzanSystem,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            foregroundColor: Colors.white,
          ),
          child: const Text('اختبار'),
        ),
      ),
      const Divider(color: Colors.white24),
      ListTile(
        title: const Text(
          'اختبار الخلفية',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: ElevatedButton(
          onPressed: _testBackgroundFunctionality,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.blue,
            foregroundColor: Colors.white,
          ),
          child: const Text('اختبار'),
        ),
      ),
      const Divider(color: Colors.white24),
      ListTile(
        title: const Text(
          'معلومات التشخيص',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: ElevatedButton(
          onPressed: _showSystemDiagnostics,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.purple,
            foregroundColor: Colors.white,
          ),
          child: const Text('عرض'),
        ),
      ),
      const Divider(color: Colors.white24),
      ListTile(
        title: const Text(
          'اختبار جميع الأصوات',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: ElevatedButton(
          onPressed: _testAllAzanSounds,
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
          ),
          child: const Text('اختبار'),
        ),
      ),
      const Divider(color: Colors.white24),
      ListTile(
        title: const Text(
          'دليل الإعداد',
          style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
        ),
        trailing: ElevatedButton(
          onPressed: _showBackgroundSetupGuide,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF00C853),
            foregroundColor: Colors.white,
          ),
          child: const Text('عرض'),
        ),
      ),
    ]);
  }

  // Test methods
  Future<void> _testCompleteAzanSystem() async {
    setState(() => _isLoading = true);
    
    try {
      await NotificationService.showImmediateNotification(
        'اختبار النظام الكامل',
        'بدء اختبار شامل لنظام الأذان'
      );
      
      await NotificationService.testAzanNotification(
        prayerName: 'test_complete',
        delaySeconds: 10,
      );
      
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1A2332),
          title: const Row(
            children: [
              Icon(Icons.rocket_launch, color: Color(0xFF00C853)),
              SizedBox(width: 8),
              Text(
                'اختبار النظام الكامل',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'تم جدولة اختبار شامل خلال 10 ثواني',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
              ),
              SizedBox(height: 16),
              Text(
                'سيتم اختبار:',
                style: TextStyle(color: Color(0xFF00C853)),
              ),
              SizedBox(height: 8),
              Text(
                '✓ التنبيهات العادية\n✓ التنبيهات مع صوت مخصص\n✓ تشغيل الأذان التلقائي\n✓ وظائف الخلفية\n✓ الاهتزاز',
                style: TextStyle(color: Colors.white70),
              ),
              SizedBox(height: 16),
              Text(
                'لاختبار الخلفية بشكل كامل، أغلق التطبيق بعد الضغط على "موافق"',
                style: TextStyle(color: Colors.orange, fontSize: 13),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('موافق', style: TextStyle(color: Color(0xFF00C853))),
            ),
          ],
        ),
      );
      
    } catch (e) {
      _showErrorMessage('خطأ في اختبار النظام الكامل: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }
Future<void> _testBackgroundFunctionality() async {
  setState(() => _isLoading = true);
  
  try {
    // Test background azan - FIXED method call
    await AzanService.testPlayAzan(selectedAzanSound);
    
    // Schedule a notification test
    await NotificationService.testAzanNotification(
      prayerName: 'background_test',
      delaySeconds: 15,
    );
    
    if (!mounted) return;
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        title: const Row(
          children: [
            Icon(Icons.schedule, color: Color(0xFF00C853)),
            SizedBox(width: 8),
            Text(
              'اختبار الخلفية مُجدول',
              style: TextStyle(color: Colors.white),
            ),
          ],
        ),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'تم جدولة اختبارات الخلفية:',
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 12),
            Text(
              '• اختبار الأذان: خلال 15 ثانية',
              style: TextStyle(color: Colors.white70),
            ),
            Text(
              '• اختبار التنبيه: خلال 15 ثانية',
              style: TextStyle(color: Colors.white70),
            ),
            SizedBox(height: 12),
            Text(
              'أغلق التطبيق الآن واتركه مغلقاً لمدة دقيقة واحدة، ثم تحقق من التنبيهات.',
              style: TextStyle(color: Color(0xFF00C853)),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('فهمت', style: TextStyle(color: Color(0xFF00C853))),
          ),
        ],
      ),
    );
    
  } catch (e) {
    _showErrorMessage('خطأ في اختبار الخلفية: ${e.toString()}');
  } finally {
    setState(() => _isLoading = false);
  }
}

  Future<void> _checkPermissions() async {
    setState(() => _isLoading = true);
    
    try {
      final permissions = await _checkAllPermissions();
      
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1A2332),
          title: const Row(
            children: [
              Icon(Icons.security, color: Colors.orange),
              SizedBox(width: 8),
              Text(
                'حالة الصلاحيات',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _buildPermissionRow('الإشعارات', permissions['notification'] ?? false),
                _buildPermissionRow('التنبيهات الدقيقة', permissions['exactAlarm'] ?? false),
                _buildPermissionRow('الموقع', permissions['location'] ?? false),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.warning, color: Colors.orange, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'نصائح مهمة:',
                            style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• أضف التطبيق لقائمة التطبيقات المُستثناة من تحسين البطارية',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      Text(
                        '• فعّل "التشغيل التلقائي" في إعدادات التطبيق',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      Text(
                        '• تأكد من تفعيل صلاحية "التنبيهات الدقيقة"',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await openAppSettings();
              },
              child: const Text('فتح الإعدادات', style: TextStyle(color: Color(0xFF00C853))),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إغلاق', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
      
    } catch (e) {
      _showErrorMessage('خطأ في فحص الصلاحيات: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildPermissionRow(String title, bool granted) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            granted ? Icons.check_circle : Icons.cancel,
            color: granted ? const Color(0xFF00C853) : Colors.red,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          Text(
            granted ? 'مُفعلة' : 'معطلة',
            style: TextStyle(
              color: granted ? const Color(0xFF00C853) : Colors.red,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _toggleForegroundService(bool enabled) async {
    try {
      if (enabled) {
        await NotificationService.startForegroundService();
        _showSuccessMessage('تم تفعيل خدمة المقدمة');
        setState(() => foregroundServiceEnabled = true);
      } else {
        await NotificationService.stopForegroundService();
        _showSuccessMessage('تم إيقاف خدمة المقدمة');
        setState(() => foregroundServiceEnabled = false);
      }
    } catch (e) {
      _showErrorMessage('خطأ في تبديل خدمة المقدمة: ${e.toString()}');
    }
  }

  Future<void> _showSystemDiagnostics() async {
    setState(() => _isLoading = true);
    
    try {
      final diagnostics = await AzanService.getSystemDiagnostics();
      
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1A2332),
          title: const Row(
            children: [
              Icon(Icons.info, color: Color(0xFF00C853)),
              SizedBox(width: 8),
              Text(
                'معلومات التشخيص',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          content: SizedBox(
            width: double.maxFinite,
            height: 500,
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDiagnosticSection('خدمة الأذان', [
                    'مُهيأة: ${diagnostics['service']?['initialized'] == true ? '✅' : '❌'}',
                    'تعمل حالياً: ${diagnostics['service']?['playing'] == true ? '✅' : '❌'}',
                    'الصلاة الحالية: ${diagnostics['service']?['currentPrayer'] ?? 'لا توجد'}',
                    'إيقاف تلقائي مُجدول: ${diagnostics['service']?['autoStopScheduled'] == true ? '✅' : '❌'}',
                  ]),
                  const SizedBox(height: 16),
                  
                  _buildDiagnosticSection('مشغل الصوت', [
                    'الحالة: ${diagnostics['audioPlayer']?['playerState'] ?? 'غير معروف'}',
                    'الموضع الحالي: ${diagnostics['audioPlayer']?['currentPosition'] ?? 'غير متاح'}',
                    'المدة الكلية: ${diagnostics['audioPlayer']?['duration'] ?? 'غير متاح'}',
                    'المنصة: ${diagnostics['audioPlayer']?['platform'] ?? 'غير محددة'}',
                  ]),
                  const SizedBox(height: 16),
                  
                  _buildDiagnosticSection('إعدادات الصوت', [
                    'مستوى الصوت: ${((diagnostics['audioSettings']?['currentAppVolume'] ?? 0.8) * 100).round()}%',
                    'مستوى النظام: ${((diagnostics['audioSettings']?['systemVolume'] ?? 0.5) * 100).round()}%',
                    'تحذير مستوى الصوت: ${diagnostics['audioSettings']?['systemVolumeWarning'] == true ? '⚠️' : '✅'}',
                    'قابلية الخلفية: ${diagnostics['backgroundCapability'] == true ? '✅' : '❌'}',
                  ]),
                  const SizedBox(height: 16),
                  
                  _buildDiagnosticSection('الأصوات المتاحة', 
                    (diagnostics['availableSounds'] as List<dynamic>? ?? [])
                        .map((sound) => '• ${AzanService.getAzanSoundDisplayName(sound.toString())}')
                        .toList()),
                  const SizedBox(height: 16),
                  
                  _buildDiagnosticSection('اختبار الأصوات', 
                    (diagnostics['soundTests'] as Map<dynamic, dynamic>? ?? {})
                        .entries
                        .map((entry) => '${AzanService.getAzanSoundDisplayName(entry.key.toString())}: ${entry.value == true ? '✅' : '❌'}')
                        .toList()),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () async {
                try {
                  await AzanService.initialize();
                  await NotificationService.rescheduleNotifications();
                  _showSuccessMessage('تم إعادة تهيئة جميع الخدمات');
                  Navigator.of(context).pop();
                } catch (e) {
                  _showErrorMessage('فشل في إعادة التهيئة: ${e.toString()}');
                }
              },
              child: const Text('إعادة تهيئة', style: TextStyle(color: Color(0xFF00C853))),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إغلاق', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } catch (e) {
      _showErrorMessage('خطأ في عرض معلومات التشخيص: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Widget _buildDiagnosticSection(String title, List<String> items) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF00C853).withOpacity(0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF00C853),
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 8),
          ...items.map((item) => Padding(
            padding: const EdgeInsets.only(bottom: 4),
            child: Text(
              item,
              style: const TextStyle(color: Colors.white70, fontSize: 13),
            ),
          )),
        ],
      ),
    );
  }

  Future<void> _testAllAzanSounds() async {
    setState(() => _isLoading = true);
    
    try {
      final results = await AzanService.testAllAudioFiles();
      
      if (!mounted) return;
      
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          backgroundColor: const Color(0xFF1A2332),
          title: const Row(
            children: [
              Icon(Icons.library_music, color: Color(0xFF00C853)),
              SizedBox(width: 8),
              Text(
                'نتائج اختبار الأصوات',
                style: TextStyle(color: Colors.white),
              ),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: results.entries.map((entry) {
              return ListTile(
                leading: Icon(
                  entry.value ? Icons.check_circle : Icons.error,
                  color: entry.value ? const Color(0xFF00C853) : Colors.red,
                ),
                title: Text(
                  AzanService.getAzanSoundDisplayName(entry.key),
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  entry.value ? 'يعمل بشكل صحيح' : 'خطأ في التشغيل',
                  style: TextStyle(
                    color: entry.value ? const Color(0xFF00C853) : Colors.red,
                  ),
                ),
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('إغلاق', style: TextStyle(color: Colors.white)),
            ),
          ],
        ),
      );
    } catch (e) {
      _showErrorMessage('خطأ في اختبار الأصوات: ${e.toString()}');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _showBackgroundSetupGuide() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        title: const Row(
          children: [
            Icon(Icons.settings, color: Color(0xFF00C853)),
            SizedBox(width: 8),
            Text(
              'دليل إعداد تشغيل الخلفية',
              style: TextStyle(color: Colors.white, fontSize: 18),
            ),
          ],
        ),
        content: SizedBox(
          width: double.maxFinite,
          height: 500,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF00C853).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFF00C853).withOpacity(0.3)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'للحصول على أفضل أداء:',
                        style: TextStyle(color: Color(0xFF00C853), fontWeight: FontWeight.bold),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• أضف التطبيق لقائمة التطبيقات المُستثناة من تحسين البطارية',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      Text(
                        '• فعّل "التشغيل التلقائي" في إعدادات التطبيق',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      Text(
                        '• تأكد من تفعيل صلاحية "التنبيهات الدقيقة"',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                
                const Text(
                  'خطوات إعداد النظام:',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                ),
                const SizedBox(height: 12),
                
                _buildSetupStep('1', 'إعدادات البطارية', [
                  'اذهب إلى إعدادات الهاتف',
                  'ابحث عن "تحسين البطارية" أو "Battery Optimization"',
                  'ابحث عن تطبيق "دليل المسلم"',
                  'اختر "عدم التحسين" أو "Don\'t optimize"',
                ]),
                
                _buildSetupStep('2', 'التشغيل التلقائي', [
                  'في إعدادات الهاتف، ابحث عن "Auto Start"',
                  'أو "إدارة التطبيقات" > "تطبيقات خاصة"',
                  'فعّل "التشغيل التلقائي" لتطبيق دليل المسلم',
                ]),
                
                _buildSetupStep('3', 'التنبيهات الدقيقة', [
                  'في إعدادات التطبيق',
                  'تأكد من تفعيل "التنبيهات الدقيقة"',
                  'أو "Schedule Exact Alarms"',
                ]),
                
                _buildSetupStep('4', 'إعدادات إضافية', [
                  'فعّل "إظهار على الشاشة المقفلة"',
                  'تأكد من عدم تفعيل "وضع توفير البطارية"',
                  'أضف التطبيق للتطبيقات المحمية',
                ]),
                
                const SizedBox(height: 16),
                
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.orange.withOpacity(0.3)),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.phone_android, color: Colors.orange, size: 20),
                          SizedBox(width: 8),
                          Text(
                            'ملاحظات خاصة بالهواتف:',
                            style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• Samsung: Settings > Apps > Special Access > Optimize battery usage',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        '• Xiaomi: Settings > Apps > Manage apps > Auto-start',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        '• Huawei: Settings > Apps > Advanced > Ignore optimizations',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      Text(
                        '• OnePlus: Settings > Battery > Battery optimization > Don\'t optimize',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              Navigator.of(context).pop();
              await openAppSettings();
            },
            child: const Text('فتح الإعدادات', style: TextStyle(color: Color(0xFF00C853))),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إغلاق', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Widget _buildSetupStep(String stepNumber, String title, List<String> instructions) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: const Color(0xFF00C853).withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: const BoxDecoration(
                  color: Color(0xFF00C853),
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: Text(
                    stepNumber,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF00C853),
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ...instructions.map((instruction) => Padding(
            padding: const EdgeInsets.only(bottom: 4, left: 44),
            child: Text(
              instruction,
              style: const TextStyle(color: Colors.white70, fontSize: 14),
            ),
          )),
        ],
      ),
    );
  }

  // Additional missing methods
  final List<String> azanSounds = ['default', 'makkah', 'madinah', 'al_aqsa', 'beautiful_voice'];

  Future<Map<String, bool>> _checkAllPermissions() async {
    try {
      final notification = await Permission.notification.isGranted;
      final location = await Permission.location.isGranted;
      final exactAlarm = await Permission.scheduleExactAlarm.isGranted;
      
      return {
        'notification': notification,
        'location': location,
        'exactAlarm': exactAlarm,
      };
    } catch (e) {
      print('Error checking permissions: $e');
      return {
        'notification': false,
        'location': false,
        'exactAlarm': false,
      };
    }
  }

  void _showTextInputDialog(String title, String currentValue, ValueChanged<String> onChanged) {
    final controller = TextEditingController(text: currentValue);
    
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF1A2332),
        title: Text(
          title,
          style: const TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            hintText: 'أدخل $title',
            hintStyle: const TextStyle(color: Colors.white54),
            enabledBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF00C853)),
            ),
            focusedBorder: const UnderlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF00C853), width: 2),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('إلغاء', style: TextStyle(color: Colors.white54)),
          ),
          TextButton(
            onPressed: () {
              onChanged(controller.text.trim());
              Navigator.of(context).pop();
            },
            child: const Text('حفظ', style: TextStyle(color: Color(0xFF00C853))),
          ),
        ],
      ),
    );
  }
}