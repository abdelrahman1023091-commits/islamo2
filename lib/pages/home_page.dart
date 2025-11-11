// home_page.dart
// ignore_for_file: avoid_print, unnecessary_to_list_in_spreads


import 'package:daleel_elmouslim/pages/settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_islamic_icons/flutter_islamic_icons.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:async';

import '../services/notification_services.dart';

// Using PrayerTimesModel from notification_services.dart - no duplicate definition needed

class SunnahRecommendation {
  final String title;
  final String description;
  final IconData icon;
  final Color color;
  final String timeContext;

  SunnahRecommendation({
    required this.title,
    required this.description,
    required this.icon,
    required this.color,
    required this.timeContext,
  });
}

class SunnahService {
  static List<SunnahRecommendation> getCurrentRecommendations(
    PrayerTimesModel prayerTimes,
    String nextPrayer,
  ) {
    final now = DateTime.now();
    final currentTimeStr = DateFormat('HH:mm').format(now);

    List<SunnahRecommendation> recommendations = [];

    // Time-based recommendations
    if (_isTimeBetween(currentTimeStr, prayerTimes.fajr, prayerTimes.sunrise)) {
      recommendations.addAll(_getFajrRecommendations());
    } else if (_isTimeBetween(
      currentTimeStr,
      prayerTimes.sunrise,
      prayerTimes.dhuhr,
    )) {
      recommendations.addAll(_getMorningRecommendations());
    } else if (_isTimeBetween(
      currentTimeStr,
      prayerTimes.dhuhr,
      prayerTimes.asr,
    )) {
      recommendations.addAll(_getDhuhrRecommendations());
    } else if (_isTimeBetween(
      currentTimeStr,
      prayerTimes.asr,
      prayerTimes.maghrib,
    )) {
      recommendations.addAll(_getAsrRecommendations());
    } else if (_isTimeBetween(
      currentTimeStr,
      prayerTimes.maghrib,
      prayerTimes.isha,
    )) {
      recommendations.addAll(_getMaghribRecommendations());
    } else {
      recommendations.addAll(_getIshaRecommendations());
    }

    // Add general recommendations
    recommendations.addAll(_getGeneralRecommendations(nextPrayer));

    return recommendations.take(4).toList(); // Limit to 4 recommendations
  }

  static bool _isTimeBetween(String current, String start, String end) {
    try {
      final currentMinutes = _timeToMinutes(current);
      final startMinutes = _timeToMinutes(start);
      final endMinutes = _timeToMinutes(end);

      if (startMinutes <= endMinutes) {
        return currentMinutes >= startMinutes && currentMinutes < endMinutes;
      } else {
        // Handle overnight periods (like Isha to Fajr)
        return currentMinutes >= startMinutes || currentMinutes < endMinutes;
      }
    } catch (e) {
      return false;
    }
  }

  static int _timeToMinutes(String time) {
    final parts = time.split(':');
    return int.parse(parts[0]) * 60 + int.parse(parts[1]);
  }

  static List<SunnahRecommendation> _getFajrRecommendations() {
    return [
      SunnahRecommendation(
        title: "أذكار ما بعد الفجر",
        description: "الاستغفار والذكر بعد صلاة الفجر حتى طلوع الشمس",
        icon: Icons.wb_cloudy_outlined,
        color: const Color(0xFF00C853),
        timeContext: "بعد الفجر",
      ),
      SunnahRecommendation(
        title: "تلاوة القرآن الكريم",
        description: "أفضل أوقات التلاوة في الساعة الأولى من النهار",
        icon: Icons.menu_book,
        color: const Color(0xFF00C853),
        timeContext: "الفجر إلى الشروق",
      ),
    ];
  }

  static List<SunnahRecommendation> _getMorningRecommendations() {
    return [
      SunnahRecommendation(
        title: "أذكار الصباح",
        description: "قراءة أذكار الصباح والتسبيح",
        icon: Icons.wb_sunny,
        color: const Color(0xFF00C853),
        timeContext: "بعد الشروق",
      ),
      SunnahRecommendation(
        title: "صلاة الضحى",
        description: "من ركعتين إلى ثمان ركعات في وقت الضحى",
        icon: Icons.self_improvement,
        color: const Color(0xFF00C853),
        timeContext: "الضحى",
      ),
    ];
  }

  static List<SunnahRecommendation> _getDhuhrRecommendations() {
    return [
      SunnahRecommendation(
        title: "السنن الرواتب",
        description: "أربع ركعات قبل الظهر وركعتان بعدها",
        icon: Icons.wb_sunny_outlined,
        color: const Color(0xFF00C853),
        timeContext: "وقت الظهر",
      ),
      SunnahRecommendation(
        title: "الدعاء والاستغفار",
        description: "الإكثار من الدعاء في منتصف النهار",
        icon: Icons.favorite,
        color: const Color(0xFF00C853),
        timeContext: "بعد الظهر",
      ),
    ];
  }

  static List<SunnahRecommendation> _getAsrRecommendations() {
    return [
      SunnahRecommendation(
        title: "التسبيح والتحميد",
        description: "الإكثار من التسبيح والحمد قبل المغرب",
        icon: Icons.wb_cloudy,
        color: const Color(0xFF00C853),
        timeContext: "العصر",
      ),
      SunnahRecommendation(
        title: "الدعاء قبل المغرب",
        description: "الدعاء والاستغفار في آخر وقت العصر",
        icon: Icons.mosque,
        color: const Color(0xFF00C853),
        timeContext: "قبل المغرب",
      ),
    ];
  }

  static List<SunnahRecommendation> _getMaghribRecommendations() {
    return [
      SunnahRecommendation(
        title: "الدعاء عند المغرب",
        description: "وقت إجابة الدعاء بين المغرب والعشاء",
        icon: Icons.wb_twilight,
        color: const Color(0xFF00C853),
        timeContext: "المغرب",
      ),
      SunnahRecommendation(
        title: "أذكار المساء",
        description: "أذكار المساء والاستغفار",
        icon: Icons.nights_stay,
        color: const Color(0xFF00C853),
        timeContext: "بعد المغرب",
      ),
    ];
  }

  static List<SunnahRecommendation> _getIshaRecommendations() {
    return [
      SunnahRecommendation(
        title: "قيام الليل",
        description: "الصلاة في الثلث الأخير من الليل",
        icon: Icons.nightlight_round,
        color: const Color(0xFF00C853),
        timeContext: "الليل",
      ),
      SunnahRecommendation(
        title: "أذكار النوم",
        description: "قراءة آية الكرسي والمعوذات قبل النوم",
        icon: Icons.bedtime,
        color: const Color(0xFF00C853),
        timeContext: "قبل النوم",
      ),
    ];
  }

  static List<SunnahRecommendation> _getGeneralRecommendations(
    String nextPrayer,
  ) {
    return [
      SunnahRecommendation(
        title: "الاستعداد للصلاة القادمة",
        description: "الوضوء والتوجه للمسجد لصلاة $nextPrayer",
        icon: Icons.access_time,
        color: const Color(0xFF00C853),
        timeContext: "قبل $nextPrayer",
      ),
    ];
  }
}

enum DataSource { fresh, cached, fallback, error }

class ApiResult {
  final PrayerTimesModel? data;
  final DataSource source;
  final String message;
  final bool success;

  ApiResult({
    required this.data,
    required this.source,
    required this.message,
    required this.success,
  });
}

class PrayerTimesService {
  static const String baseUrl = 'http://api.aladhan.com/v1';
  static const int requestTimeout = 15;

  static Future<ApiResult> getPrayerTimesByCoordinates(
    double latitude,
    double longitude,
  ) async {
    try {
      final now = DateTime.now();
      final dateString = DateFormat('dd-MM-yyyy').format(now);

      final url = Uri.parse(
        '$baseUrl/timings/$dateString?latitude=$latitude&longitude=$longitude&method=5',
      );

      final response = await http
          .get(url)
          .timeout(
            const Duration(seconds: requestTimeout),
            onTimeout: () => throw TimeoutException(
              'API request timed out',
              const Duration(seconds: requestTimeout),
            ),
          );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final prayerTimes = PrayerTimesModel.fromJson(data['data']['timings']);

        await _saveToLocal(latitude, longitude, prayerTimes);

        return ApiResult(
          data: prayerTimes,
          source: DataSource.fresh,
          message: 'Fresh data loaded successfully',
          success: true,
        );
      } else {
        throw Exception('API returned status code: ${response.statusCode}');
      }
    } on TimeoutException {
      print('API request timed out, trying cached data');
      final cached = await _getFromLocal();
      return ApiResult(
        data: cached,
        source: DataSource.cached,
        message: 'API timeout - Using cached data',
        success: cached != null,
      );
    } catch (e) {
      print('API request failed: $e');
      final cached = await _getFromLocal();
      if (cached != null) {
        return ApiResult(
          data: cached,
          source: DataSource.cached,
          message: 'API failed - Using cached data',
          success: true,
        );
      }
      return _getFallbackTimes();
    }
  }

  static ApiResult _getFallbackTimes() {
    return ApiResult(
      data: PrayerTimesModel(
        fajr: '04:30',
        sunrise: '06:00',
        dhuhr: '12:00',
        asr: '15:30',
        sunset: '18:00',
        maghrib: '18:00',
        isha: '19:30',
        imsak: '04:20',
        midnight: '00:00',
      ),
      source: DataSource.fallback,
      message: 'Using approximate prayer times',
      success: true,
    );
  }

  static Future<void> _saveToLocal(
    double latitude,
    double longitude,
    PrayerTimesModel prayerTimes,
  ) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final data = {
        'latitude': latitude.toString(),
        'longitude': longitude.toString(),
        'date': DateFormat('yyyy-MM-dd').format(DateTime.now()),
        'timestamp': DateTime.now().millisecondsSinceEpoch,
        'fajr': prayerTimes.fajr,
        'sunrise': prayerTimes.sunrise,
        'dhuhr': prayerTimes.dhuhr,
        'asr': prayerTimes.asr,
        'sunset': prayerTimes.sunset,
        'maghrib': prayerTimes.maghrib,
        'isha': prayerTimes.isha,
        'imsak': prayerTimes.imsak,
        'midnight': prayerTimes.midnight,
      };
      await prefs.setString('cached_prayer_times', json.encode(data));
    } catch (e) {
      print('Failed to save to local storage: $e');
    }
  }

  static Future<PrayerTimesModel?> _getFromLocal() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final cachedData = prefs.getString('cached_prayer_times');

      if (cachedData != null) {
        final data = json.decode(cachedData);
        final cachedDate = data['date'];
        final today = DateFormat('yyyy-MM-dd').format(DateTime.now());

        if (cachedDate == today) {
          return PrayerTimesModel(
            fajr: data['fajr'],
            sunrise: data['sunrise'],
            dhuhr: data['dhuhr'],
            asr: data['asr'],
            sunset: data['sunset'],
            maghrib: data['maghrib'],
            isha: data['isha'],
            imsak: data['imsak'],
            midnight: data['midnight'],
          );
        }
      }
    } catch (e) {
      print('Failed to get from local storage: $e');
    }
    return null;
  }

  static Future<ApiResult> getPrayerTimesByCity(String city) async {
    try {
      final now = DateTime.now();
      final dateString = DateFormat('dd-MM-yyyy').format(now);

      final url = Uri.parse(
        '$baseUrl/timingsByCity/$dateString?city=$city&method=5',
      );

      final response = await http
          .get(url)
          .timeout(const Duration(seconds: requestTimeout));

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final prayerTimes = PrayerTimesModel.fromJson(data['data']['timings']);
        return ApiResult(
          data: prayerTimes,
          source: DataSource.fresh,
          message: 'City data loaded successfully',
          success: true,
        );
      } else {
        throw Exception(
          'City API returned status code: ${response.statusCode}',
        );
      }
    } catch (e) {
      print('Error fetching prayer times by city: $e');
      return ApiResult(
        data: null,
        source: DataSource.error,
        message: 'Failed to load city data',
        success: false,
      );
    }
  }
}

class LocationService {
  static const int locationTimeout = 20;

  static Future<Position?> getCurrentLocation() async {
    try {
      bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        print('Location services are disabled');
        return null;
      }

      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          print('Location permissions are denied');
          return null;
        }
      }

      if (permission == LocationPermission.deniedForever) {
        print('Location permissions are permanently denied');
        return null;
      }

      try {
        return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
          timeLimit: const Duration(seconds: locationTimeout),
        );
      } on TimeoutException {
        print('High accuracy location timed out, trying medium accuracy');
        return await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.medium,
          timeLimit: const Duration(seconds: 10),
        );
      }
    } catch (e) {
      print('Error getting location: $e');
      return null;
    }
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage>
    with AutomaticKeepAliveClientMixin {
  PrayerTimesModel? prayerTimes;
  bool isLoading = false;
  String currentLocation = "Loading...";
  String currentDate = "";
  String nextPrayer = "";
  String timeUntilNext = "";
  String currentTime = "";
  String connectionStatus = "";
  DataSource? dataSource;
  List<SunnahRecommendation> sunnahRecommendations = [];
  List<bool> expandedStates = []; // Track expansion state for each card

  Timer? _timeUpdateTimer;
  Timer? _nextPrayerTimer;
  bool _isInitialized = false;
  bool _isDisposed = false;

  static const int maxApiCallsPerDay = 3;
  static const String apiCallCountKey = 'daily_api_calls';
  static const String lastApiCallDateKey = 'last_api_call_date';
  static const String successfulApiCallCountKey = 'successful_api_calls';

  @override
  bool get wantKeepAlive => true;

  @override
  void initState() {
    super.initState();
    _updateCurrentTime();
    _startTimers();
    if (!_isInitialized) {
      _initializePrayerTimes();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _timeUpdateTimer?.cancel();
    _nextPrayerTimer?.cancel();
    super.dispose();
  }

  void _startTimers() {
    _timeUpdateTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!_isDisposed && mounted) {
        _updateCurrentTime();
      }
    });

    _nextPrayerTimer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (!_isDisposed && mounted && prayerTimes != null) {
        _calculateNextPrayer();
        _updateSunnahRecommendations();
      }
    });
  }

  void _updateCurrentTime() {
    if (!_isDisposed && mounted) {
      setState(() {
        currentTime = DateFormat('HH:mm').format(DateTime.now());
        currentDate = DateFormat('EEEE, MMMM d, yyyy').format(DateTime.now());
      });
    }
  }

  void _updateSunnahRecommendations() {
    if (prayerTimes != null && mounted) {
      setState(() {
        sunnahRecommendations = SunnahService.getCurrentRecommendations(
          prayerTimes!,
          nextPrayer,
        );
        // Initialize expanded states
        expandedStates = List.generate(
          sunnahRecommendations.length,
          (index) => false,
        );
      });
    }
  }

  // ADD THIS METHOD - Schedule azan for today's prayers
  void _scheduleAzanForTodaysPrayers() async {
    if (prayerTimes != null) {
      try {
        await NotificationService.scheduleAzanNotifications(prayerTimes!);
        print('✅ Azan scheduled for today\'s prayers');
      } catch (e) {
        print('❌ Error scheduling azan: $e');
      }
    }
  }

  Future<void> _initializePrayerTimes() async {
    if (_isInitialized || _isDisposed) return;

    try {
      final cachedTimes = await PrayerTimesService._getFromLocal();
      if (cachedTimes != null && mounted) {
        setState(() {
          prayerTimes = cachedTimes;
          dataSource = DataSource.cached;
          connectionStatus = "📱 Using today's cached data";
          _calculateNextPrayer();
          _updateSunnahRecommendations();
        });
      }

      final shouldFetchFresh = await _shouldFetchFreshData();

      if (!shouldFetchFresh) {
        if (cachedTimes != null && mounted) {
          final currentCount = await SharedPreferences.getInstance().then(
            (prefs) => prefs.getInt(apiCallCountKey) ?? 0,
          );
          setState(() {
            connectionStatus =
                "💾 Daily API limit reached ($currentCount/$maxApiCallsPerDay)";
            _isInitialized = true;
          });
          // Schedule azan for today's prayers even with cached data
          _scheduleAzanForTodaysPrayers();
          return;
        }
      }

      if (cachedTimes == null && mounted) {
        setState(() {
          isLoading = true;
          connectionStatus = "🔄 Loading prayer times...";
        });
      }

      if (shouldFetchFresh) {
        await _fetchFreshPrayerTimes();
      } else if (cachedTimes == null) {
        await _loadFallbackData();
      }
    } catch (e) {
      print('Error in initialization: $e');
      await _loadFallbackData();
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
          _isInitialized = true;
        });
      }
    }
  }

  Future<bool> _shouldFetchFreshData() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
      final lastApiCallDate = prefs.getString(lastApiCallDateKey);
      final apiCallCount = prefs.getInt(apiCallCountKey) ?? 0;

      if (lastApiCallDate != today) {
        await prefs.setString(lastApiCallDateKey, today);
        await prefs.setInt(apiCallCountKey, 0);
        await prefs.setInt(successfulApiCallCountKey, 0);
        return true;
      }

      return apiCallCount < maxApiCallsPerDay;
    } catch (e) {
      print('Error checking API call limit: $e');
      return false;
    }
  }

  Future<void> _incrementApiCallCount({bool successful = false}) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final currentCount = prefs.getInt(apiCallCountKey) ?? 0;
      await prefs.setInt(apiCallCountKey, currentCount + 1);

      if (successful) {
        final successfulCount = prefs.getInt(successfulApiCallCountKey) ?? 0;
        await prefs.setInt(successfulApiCallCountKey, successfulCount + 1);
      }
    } catch (e) {
      print('Error updating API call count: $e');
    }
  }

  Future<void> _fetchFreshPrayerTimes() async {
    try {
      final position = await LocationService.getCurrentLocation();

      if (position != null) {
        if (mounted) {
          setState(() {
            currentLocation =
                "Lat: ${position.latitude.toStringAsFixed(2)}, Lon: ${position.longitude.toStringAsFixed(2)}";
            connectionStatus = "🌍 Getting prayer times...";
          });
        }

        await _incrementApiCallCount();

        final result = await PrayerTimesService.getPrayerTimesByCoordinates(
          position.latitude,
          position.longitude,
        );

        if (result.success && result.source == DataSource.fresh) {
          await _incrementApiCallCount(successful: true);
        }

        if (mounted) {
          _updateUIWithResult(result);
          // Schedule azan after getting fresh prayer times
          if (result.success && result.data != null) {
            _scheduleAzanForTodaysPrayers();
          }
        }
      } else {
        await _loadCityBasedData();
      }
    } catch (e) {
      print('Error in _fetchFreshPrayerTimes: $e');
      if (mounted) {
        setState(() {
          connectionStatus = "❌ Location error";
        });
      }
      await _loadCityBasedData();
    }
  }

  Future<void> _loadCityBasedData() async {
    try {
      if (mounted) {
        setState(() {
          connectionStatus = "🌍 Loading city data...";
        });
      }

      final result = await PrayerTimesService.getPrayerTimesByCity("Cairo");

      if (mounted) {
        if (result.success) {
          setState(() {
            prayerTimes = result.data;
            currentLocation = "Cairo, Egypt (Default)";
            connectionStatus = "🌍 ${result.message}";
            dataSource = result.source;
            _calculateNextPrayer();
            _updateSunnahRecommendations();
          });
          // Schedule azan for city-based data
          _scheduleAzanForTodaysPrayers();
        } else {
          await _loadFallbackData();
        }
      }
    } catch (e) {
      print('Error loading city data: $e');
      await _loadFallbackData();
    }
  }

  Future<void> _loadFallbackData() async {
    final result = PrayerTimesService._getFallbackTimes();
    if (mounted) {
      setState(() {
        prayerTimes = result.data;
        currentLocation = "Approximate Location";
        connectionStatus = "⚠️ ${result.message}";
        dataSource = result.source;
        _calculateNextPrayer();
        _updateSunnahRecommendations();
      });
      // Schedule azan even for fallback data
      _scheduleAzanForTodaysPrayers();
    }
  }

  void _updateUIWithResult(ApiResult result) {
    if (!mounted) return;

    final currentCount = SharedPreferences.getInstance().then(
      (prefs) => prefs.getInt(apiCallCountKey) ?? 0,
    );

    setState(() {
      if (result.data != null) {
        prayerTimes = result.data;
        _calculateNextPrayer();
        _updateSunnahRecommendations();
      }

      dataSource = result.source;

      switch (result.source) {
        case DataSource.fresh:
          currentCount.then((count) {
            if (mounted) {
              setState(() {
                connectionStatus =
                    "🟢 ${result.message} ($count/$maxApiCallsPerDay)";
              });
            }
          });
          break;
        case DataSource.cached:
          connectionStatus = "🔴 ${result.message}";
          break;
        case DataSource.fallback:
          connectionStatus = "⚠️ ${result.message}";
          break;
        case DataSource.error:
          connectionStatus = "❌ ${result.message}";
          break;
      }
    });
  }

  void _calculateNextPrayer() {
    if (prayerTimes == null || _isDisposed) return;

    final now = DateTime.now();
    final prayers = [
      {"name": "Fajr", "time": prayerTimes!.fajr},
      {"name": "Sunrise", "time": prayerTimes!.sunrise},
      {"name": "Dhuhr", "time": prayerTimes!.dhuhr},
      {"name": "Asr", "time": prayerTimes!.asr},
      {"name": "Maghrib", "time": prayerTimes!.maghrib},
      {"name": "Isha", "time": prayerTimes!.isha},
    ];

    DateTime? nextPrayerTime;
    String nextPrayerName = "";

    for (var prayer in prayers) {
      final timeStr = prayer["time"] as String;
      final prayerTime = _parseTime(timeStr, now);

      if (prayerTime != null && prayerTime.isAfter(now)) {
        nextPrayerTime = prayerTime;
        nextPrayerName = prayer["name"] as String;
        break;
      }
    }

    if (nextPrayerTime == null) {
      final tomorrowFajr = _parseTime(
        prayerTimes!.fajr,
        now.add(const Duration(days: 1)),
      );
      if (tomorrowFajr != null) {
        nextPrayerTime = tomorrowFajr;
        nextPrayerName = "Fajr";
      }
    }

    if (nextPrayerTime != null && mounted) {
      final difference = nextPrayerTime.difference(now);
      final hours = difference.inHours;
      final minutes = difference.inMinutes % 60;

      setState(() {
        nextPrayer = nextPrayerName;
        timeUntilNext = "${hours}h ${minutes}min left";
      });
    }
  }

  DateTime? _parseTime(String timeStr, DateTime referenceDate) {
    try {
      final parts = timeStr.split(':');
      if (parts.length >= 2) {
        return DateTime(
          referenceDate.year,
          referenceDate.month,
          referenceDate.day,
          int.parse(parts[0]),
          int.parse(parts[1]),
        );
      }
    } catch (e) {
      print('Error parsing time $timeStr: $e');
    }
    return null;
  }

  Future<void> _refreshPrayerTimes() async {
    if (isLoading) return;

    _isInitialized = false;
    await _initializePrayerTimes();
  }

  void _showRefreshInfo(BuildContext context, bool canRefresh) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFF0D1B2A),
        title: const Text(
          'Refresh Information',
          style: TextStyle(color: Colors.white),
        ),
        content: FutureBuilder<String>(
          future: _getRefreshStatus(),
          builder: (context, snapshot) {
            return Text(
              snapshot.data ?? 'Loading...',
              style: const TextStyle(color: Colors.white70),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('OK', style: TextStyle(color: Color(0xFF00C853))),
          ),
        ],
      ),
    );
  }

  Future<String> _getRefreshStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    final lastApiCallDate = prefs.getString(lastApiCallDateKey);
    final apiCallCount = prefs.getInt(apiCallCountKey) ?? 0;
    final successfulCalls = prefs.getInt(successfulApiCallCountKey) ?? 0;

    String status = 'API Calls Today: $apiCallCount/$maxApiCallsPerDay\n';
    status += 'Successful Calls: $successfulCalls\n';
    status += 'Data Source: ${_getDataSourceName()}\n';

    if (lastApiCallDate != today) {
      status += 'Resets at midnight\n';
    }

    if (apiCallCount >= maxApiCallsPerDay) {
      status += '\nDaily limit reached. Using cached data until tomorrow.';
    } else {
      status += '\nLong press refresh button to see this info.';
    }

    return status;
  }

  String _getDataSourceName() {
    switch (dataSource) {
      case DataSource.fresh:
        return 'Fresh API Data';
      case DataSource.cached:
        return 'Cached Data';
      case DataSource.fallback:
        return 'Approximate Times';
      case DataSource.error:
        return 'Error State';
      default:
        return 'Unknown';
    }
  }

  List<Widget> _buildPrayerTimesRow() {
    if (prayerTimes == null) return [];

    final prayers = [
      {
        "name": "Fajr",
        "time": prayerTimes!.fajr,
        "icon": Icons.wb_cloudy_outlined,
      },
      {
        "name": "Dhuhr",
        "time": prayerTimes!.dhuhr,
        "icon": Icons.wb_sunny_outlined,
      },
      {"name": "Asr", "time": prayerTimes!.asr, "icon": Icons.wb_cloudy},
      {
        "name": "Maghrib",
        "time": prayerTimes!.maghrib,
        "icon": Icons.wb_twilight,
      },
      {
        "name": "Isha",
        "time": prayerTimes!.isha,
        "icon": Icons.nightlight_round,
      },
    ];

    return prayers.map((prayer) {
      final isNext = prayer["name"] == nextPrayer;
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                prayer['icon'] as IconData,
                color: isNext ? const Color(0xFF00C853) : Colors.white,
                size: isNext ? 32 : 28,
              ),
              const SizedBox(height: 6),
              Text(
                prayer['name'] as String,
                style: TextStyle(
                  color: isNext ? const Color(0xFF00C853) : Colors.white,
                  fontWeight: isNext ? FontWeight.bold : FontWeight.w600,
                  fontSize: isNext ? 14 : 13,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 2),
              Text(
                _formatTime(prayer['time'] as String),
                style: TextStyle(
                  color: isNext ? const Color(0xFF00C853) : Colors.white70,
                  fontSize: isNext ? 13 : 12,
                  fontWeight: isNext ? FontWeight.w600 : FontWeight.normal,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }).toList();
  }

  String _formatTime(String time24) {
    try {
      final parts = time24.split(':');
      if (parts.length >= 2) {
        final hour = int.parse(parts[0]);
        final minute = int.parse(parts[1]);

        final period = hour >= 12 ? 'PM' : 'AM';
        final hour12 = hour == 0 ? 12 : (hour > 12 ? hour - 12 : hour);

        return '${hour12.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')} $period';
      }
    } catch (e) {
      print('Error formatting time: $e');
    }
    return time24;
  }

@override
Widget build(BuildContext context) {
  super.build(context);
  final size = MediaQuery.of(context).size;
  final safePadding = MediaQuery.of(context).padding;

  return MaterialApp(
    debugShowCheckedModeBanner: false,
    home: Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: Stack(
        children: [
          // Background Image - Only for top section
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.65, // Match the header section height
            child: Image.asset(
              "images/islamic4.jpg",
              fit: BoxFit.cover,
              width: double.infinity,
              height: double.infinity,
              errorBuilder: (context, error, stackTrace) {
                return Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Color(0xFF0D1B2A),
                        Color(0xFF1A2332),
                      ],
                    ),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.mosque,
                      color: Color(0xFF00C853),
                      size: 64,
                    ),
                  ),
                );
              },
            ),
          ),
          
          // Dark overlay for better text visibility - Only for top section
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: size.height * 0.65, // Match the header section height
            child: Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    const Color(0xFF0D1B2A).withOpacity(0.4),
                    const Color(0xFF0D1B2A).withOpacity(0.6),
                    const Color(0xFF0D1B2A).withOpacity(0.9),
                  ],
                  stops: const [0.0, 0.5, 1.0],
                ),
              ),
            ),
          ),
          
          // Main Content with CustomScrollView
          CustomScrollView(
            slivers: [
              // Header Section with Prayer Times
              SliverToBoxAdapter(
                child: SizedBox(
                  height: size.height * 0.65,
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          // Loading indicator
                          if (isLoading)
                            const Padding(
                              padding: EdgeInsets.only(bottom: 20),
                              child: CircularProgressIndicator(color: Color(0xFF00C853)),
                            ),
                          
                          // Location and Date
                          Flexible(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  currentLocation,
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.white70,
                                  ),
                                  textAlign: TextAlign.center,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  currentDate,
                                  style: const TextStyle(
                                    fontSize: 14,
                                    color: Colors.white60,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                                if (connectionStatus.isNotEmpty) ...[
                                  const SizedBox(height: 5),
                                  Text(
                                    connectionStatus,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.white60,
                                    ),
                                    textAlign: TextAlign.center,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          
                          const SizedBox(height: 20),
                          
                          // Current Time
                          FittedBox(
                            child: Text(
                              currentTime,
                              style: const TextStyle(
                                fontSize: 64,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                shadows: [
                                  Shadow(
                                    offset: Offset(0, 2),
                                    blurRadius: 4,
                                    color: Colors.black26,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          
                          const SizedBox(height: 10),
                          
                          // Next Prayer Info
                          if (nextPrayer.isNotEmpty)
                            Container(
                              margin: const EdgeInsets.symmetric(horizontal: 16),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF00C853),
                                    Color(0xFF4CAF50),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF00C853).withOpacity(0.4),
                                    blurRadius: 8,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: FittedBox(
                                child: Text(
                                  "$nextPrayer: $timeUntilNext",
                                  style: const TextStyle(
                                    fontSize: 16,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                          
                          const SizedBox(height: 25),
                          
                          // Prayer Times Row
                          if (prayerTimes != null)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                children: _buildPrayerTimesRow(),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              
              // Curved Overlay Section for Sunnah Recommendations
              SliverToBoxAdapter(
                child: Container(
                  transform: Matrix4.translationValues(0, -30, 0),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Color(0xFF1A2332),
                          Color(0xFF2D3748),
                        ],
                      ),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(40),
                        topRight: Radius.circular(40),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, -10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Decorative handle bar
                        Container(
                          margin: const EdgeInsets.only(top: 12, bottom: 8),
                          height: 4,
                          width: 40,
                          decoration: BoxDecoration(
                            color: const Color(0xFF00C853).withOpacity(0.6),
                            borderRadius: BorderRadius.circular(2),
                          ),
                        ),
                        
                        // Header
                        Container(
                          padding: const EdgeInsets.fromLTRB(20, 12, 20, 16),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  gradient: const LinearGradient(
                                    colors: [
                                      Color(0xFF00C853),
                                      Color(0xFF4CAF50),
                                    ],
                                    begin: Alignment.topLeft,
                                    end: Alignment.bottomRight,
                                  ),
                                  borderRadius: BorderRadius.circular(12),
                                  boxShadow: [
                                    BoxShadow(
                                      color: const Color(0xFF00C853).withOpacity(0.4),
                                      blurRadius: 8,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: const Icon(
                                  Icons.lightbulb_outline,
                                  color: Colors.white,
                                  size: 18,
                                ),
                              ),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'سنن الوقت الحالي',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        
                        // Enhanced Recommendations List - Expandable cards
                        if (sunnahRecommendations.isNotEmpty)
                          ...sunnahRecommendations.asMap().entries.map((entry) {
                            final index = entry.key;
                            final recommendation = entry.value;
                            
                            return AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              curve: Curves.easeInOut,
                              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 6),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withOpacity(expandedStates.length > index && expandedStates[index] ? 0.20 : 0.15),
                                    Colors.white.withOpacity(expandedStates.length > index && expandedStates[index] ? 0.12 : 0.08),
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                ),
                                borderRadius: BorderRadius.circular(18),
                                border: Border.all(
                                  color: const Color(0xFF00C853).withOpacity(expandedStates.length > index && expandedStates[index] ? 0.6 : 0.4),
                                  width: expandedStates.length > index && expandedStates[index] ? 1.5 : 1.2,
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(expandedStates.length > index && expandedStates[index] ? 0.25 : 0.2),
                                    blurRadius: expandedStates.length > index && expandedStates[index] ? 15 : 10,
                                    offset: Offset(0, expandedStates.length > index && expandedStates[index] ? 6 : 4),
                                  ),
                                ],
                              ),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(18),
                                  onTap: () {
                                    setState(() {
                                      if (expandedStates.length <= index) {
                                        expandedStates = List.generate(
                                          sunnahRecommendations.length,
                                          (i) => i == index,
                                        );
                                      } else {
                                        expandedStates[index] = !expandedStates[index];
                                      }
                                    });
                                  },
                                  child: Padding(
                                    padding: const EdgeInsets.all(14),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        // Header row with icon, title, time, and expand indicator
                                        Row(
                                          children: [
                                            // Icon container
                                            Container(
                                              width: 42,
                                              height: 42,
                                              decoration: BoxDecoration(
                                                gradient: const LinearGradient(
                                                  colors: [
                                                    Color(0xFF00C853),
                                                    Color(0xFF4CAF50),
                                                  ],
                                                  begin: Alignment.topLeft,
                                                  end: Alignment.bottomRight,
                                                ),
                                                borderRadius: BorderRadius.circular(14),
                                                boxShadow: [
                                                  BoxShadow(
                                                    color: const Color(0xFF00C853).withOpacity(0.4),
                                                    blurRadius: 8,
                                                    offset: const Offset(0, 3),
                                                  ),
                                                ],
                                              ),
                                              child: Center(
                                                child: Icon(
                                                  recommendation.icon,
                                                  color: Colors.white,
                                                  size: 20,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            
                                            // Title text
                                            Expanded(
                                              child: Text(
                                                recommendation.title,
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                  height: 1.3,
                                                ),
                                                maxLines: 2,
                                                overflow: TextOverflow.ellipsis,
                                              ),
                                            ),
                                            
                                            const SizedBox(width: 8),
                                            
                                            // Time context badge
                                            Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                gradient: LinearGradient(
                                                  colors: [
                                                    const Color(0xFF00C853).withOpacity(0.25),
                                                    const Color(0xFF00C853).withOpacity(0.15),
                                                  ],
                                                ),
                                                borderRadius: BorderRadius.circular(10),
                                                border: Border.all(
                                                  color: const Color(0xFF00C853).withOpacity(0.5),
                                                  width: 1,
                                                ),
                                              ),
                                              child: Text(
                                                recommendation.timeContext,
                                                style: const TextStyle(
                                                  fontSize: 11,
                                                  color: Color(0xFF00C853),
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ),
                                            
                                            const SizedBox(width: 8),
                                            
                                            // Expand/Collapse indicator
                                            AnimatedRotation(
                                              turns: expandedStates.length > index && expandedStates[index] ? 0.5 : 0,
                                              duration: const Duration(milliseconds: 300),
                                              child: const Icon(
                                                Icons.keyboard_arrow_down,
                                                color: Color(0xFF00C853),
                                                size: 24,
                                              ),
                                            ),
                                          ],
                                        ),
                                        
                                        // Expandable description section
                                        if (expandedStates.length > index && expandedStates[index])
                                          Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const SizedBox(height: 12),
                                              
                                              // Divider
                                              Container(
                                                height: 1,
                                                decoration: BoxDecoration(
                                                  gradient: LinearGradient(
                                                    colors: [
                                                      const Color(0xFF00C853).withOpacity(0.3),
                                                      const Color(0xFF00C853).withOpacity(0.1),
                                                      const Color(0xFF00C853).withOpacity(0.3),
                                                    ],
                                                  ),
                                                ),
                                              ),
                                              
                                              const SizedBox(height: 12),
                                              
                                              // Description with icon
                                              Row(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Container(
                                                    padding: const EdgeInsets.all(6),
                                                    decoration: BoxDecoration(
                                                      color: const Color(0xFF00C853).withOpacity(0.2),
                                                      borderRadius: BorderRadius.circular(8),
                                                    ),
                                                    child: const Icon(
                                                      Icons.info_outline,
                                                      color: Color(0xFF00C853),
                                                      size: 16,
                                                    ),
                                                  ),
                                                  const SizedBox(width: 10),
                                                  Expanded(
                                                    child: Text(
                                                      recommendation.description,
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        color: Colors.white.withOpacity(0.9),
                                                        height: 1.5,
                                                        letterSpacing: 0.3,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              
                                              const SizedBox(height: 8),
                                              
                                              // Tap to close hint
                                              Center(
                                                child: Container(
                                                  padding: const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 4,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: const Color(0xFF00C853).withOpacity(0.1),
                                                    borderRadius: BorderRadius.circular(12),
                                                    border: Border.all(
                                                      color: const Color(0xFF00C853).withOpacity(0.3),
                                                      width: 1,
                                                    ),
                                                  ),
                                                  child: Text(
                                                    'اضغط للإغلاق',
                                                    style: TextStyle(
                                                      fontSize: 10,
                                                      color: const Color(0xFF00C853).withOpacity(0.8),
                                                      fontWeight: FontWeight.w500,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          }).toList()
                        else
                          Container(
                            margin: const EdgeInsets.all(20),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  Colors.white.withOpacity(0.12),
                                  Colors.white.withOpacity(0.06),
                                ],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: const Color(0xFF00C853).withOpacity(0.3),
                                width: 1,
                              ),
                            ),
                            child: const Center(
                              child: Column(
                                children: [
                                  CircularProgressIndicator(
                                    color: Color(0xFF00C853),
                                    strokeWidth: 2,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    'Loading recommendations...',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        
                        // Bottom padding
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          
          // Settings Button - New positioning at top left
          Positioned(
            top: safePadding.top + 16,
            left: 20,
            child: Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [
                    Color(0xFF00C853),
                    Color(0xFF4CAF50),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF00C853).withOpacity(0.4),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Material(
                color: Colors.transparent,
                child: InkWell(
                  borderRadius: BorderRadius.circular(28),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const SettingsPage(),
                      ),
                    );
                  },
                  child: Container(
                    width: 56,
                    height: 56,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.settings,
                      color: Colors.white,
                      size: 28,
                    ),
                  ),
                ),
              ),
            ),
          ),
          
          // Floating Refresh Button - Moved to top right
          Positioned(
            top: safePadding.top + 16,
            right: 20,
            child: FutureBuilder<bool>(
              future: _shouldFetchFreshData(),
              builder: (context, snapshot) {
                final canRefresh = snapshot.data ?? false;
                return GestureDetector(
                  onLongPress: () => _showRefreshInfo(context, canRefresh),
                  child: Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: canRefresh
                            ? [
                                const Color(0xFF00C853),
                                const Color(0xFF4CAF50),
                              ]
                            : [
                                Colors.grey.shade600,
                                Colors.grey.shade700,
                              ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: (canRefresh ? const Color(0xFF00C853) : Colors.grey)
                              .withOpacity(0.4),
                          blurRadius: 12,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: Material(
                      color: Colors.transparent,
                      child: InkWell(
                        borderRadius: BorderRadius.circular(28),
                        onTap: (isLoading || !canRefresh) ? null : _refreshPrayerTimes,
                        child: Container(
                          width: 56,
                          height: 56,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                          ),
                          child: Stack(
                            children: [
                              const Center(
                                child: Icon(
                                  Icons.refresh,
                                  color: Colors.white,
                                  size: 28,
                                ),
                              ),
                              if (!canRefresh && !isLoading)
                                Positioned(
                                  right: 8,
                                  top: 8,
                                  child: Container(
                                    padding: const EdgeInsets.all(3),
                                    decoration: BoxDecoration(
                                      color: Colors.orange.shade600,
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Text(
                                      '!',
                                      style: TextStyle(
                                        color: Colors.white,
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}}