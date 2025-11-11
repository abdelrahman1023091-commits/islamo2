// azan_services.dart - COMPLETE VERSION WITH ALL METHODS
// Includes: Background playback + All utility methods

import 'package:audioplayers/audioplayers.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vibration/vibration.dart';
import 'dart:developer' as developer;
import 'dart:async';
import 'dart:io' show Platform;
import 'package:flutter/services.dart';

class AzanService {
  static AudioPlayer? _audioPlayer;
  static bool _isPlaying = false;
  static bool _isInitialized = false;
  static Timer? _fadeOutTimer;
  static String? _currentlyPlaying;
  static StreamSubscription<PlayerState>? _playerStateSubscription;
  static StreamSubscription<Duration>? _positionSubscription;

  // Initialize the service with proper audio configuration
  static Future<void> initialize() async {
    try {
      if (_audioPlayer != null) {
        await _disposePlayer();
      }
      
      _audioPlayer = AudioPlayer();
      
      // FIXED: Set player mode for background playback
      await _audioPlayer!.setPlayerMode(PlayerMode.mediaPlayer);
      
      // FIXED: Configure audio context for Android background playback
      if (Platform.isAndroid) {
        await _audioPlayer!.setAudioContext(
          AudioContext(
            android: AudioContextAndroid(
              isSpeakerphoneOn: true,
              stayAwake: true,
              contentType: AndroidContentType.music,
              usageType: AndroidUsageType.alarm,
              audioFocus: AndroidAudioFocus.gain,
            ),
          ),
        );
      }
      
      // Setup completion listener
      _audioPlayer!.onPlayerComplete.listen((event) {
        _isPlaying = false;
        _currentlyPlaying = null;
        _fadeOutTimer?.cancel();
        developer.log('Azan playback completed', name: 'AzanService');
      });
      
      // Setup state change listener
      _playerStateSubscription?.cancel();
      _playerStateSubscription = _audioPlayer!.onPlayerStateChanged.listen((state) {
        developer.log('Audio player state: $state', name: 'AzanService');
        switch (state) {
          case PlayerState.stopped:
          case PlayerState.completed:
          case PlayerState.disposed:
            _isPlaying = false;
            _currentlyPlaying = null;
            _fadeOutTimer?.cancel();
            break;
          case PlayerState.playing:
            _isPlaying = true;
            break;
          default:
            break;
        }
      });
      
      // Setup position listener
      _positionSubscription?.cancel();
      _positionSubscription = _audioPlayer!.onPositionChanged.listen((position) {
        if (position.inSeconds % 10 == 0 && position.inSeconds > 0) {
          developer.log('Azan position: ${position.inSeconds}s', name: 'AzanService');
        }
      });
      
      _isInitialized = true;
      developer.log('✅ AzanService initialized successfully', name: 'AzanService');
    } catch (e) {
      developer.log('❌ Error initializing AzanService: $e', name: 'AzanService');
      _isInitialized = false;
      _audioPlayer = null;
      rethrow;
    }
  }

  // Dispose player safely
  static Future<void> _disposePlayer() async {
    try {
      await _playerStateSubscription?.cancel();
      await _positionSubscription?.cancel();
      
      if (_audioPlayer != null) {
        await _audioPlayer!.stop();
        await _audioPlayer!.dispose();
      }
      
      _playerStateSubscription = null;
      _positionSubscription = null;
      _audioPlayer = null;
      _isPlaying = false;
      _currentlyPlaying = null;
      
      developer.log('AudioPlayer disposed', name: 'AzanService');
    } catch (e) {
      developer.log('Error disposing AudioPlayer: $e', name: 'AzanService');
    }
  }

  // MAIN METHOD: Play azan
  static Future<void> playAzan({
    required String prayerName,
    String? soundChoice,
    Duration? duration,
  }) async {
    try {
      developer.log('🔔 Playing azan for: $prayerName', name: 'AzanService');
      
      if (!_isInitialized || _audioPlayer == null) {
        await initialize();
      }

      final prefs = await SharedPreferences.getInstance();
      final selectedSound = soundChoice ?? prefs.getString('selected_azan_sound') ?? 'default';
      final playDuration = duration ?? const Duration(minutes: 5);

      bool azanEnabled = prefs.getBool('azan_enabled') ?? true;
      if (!azanEnabled) {
        developer.log('Azan is disabled globally', name: 'AzanService');
        return;
      }

      final prayerKey = prayerName.toLowerCase().replaceAll(' ', '_');
      if (['fajr', 'dhuhr', 'asr', 'maghrib', 'isha'].contains(prayerKey)) {
        bool prayerAzanEnabled = prefs.getBool('${prayerKey}_azan_enabled') ?? true;
        if (!prayerAzanEnabled) {
          developer.log('Azan disabled for $prayerName', name: 'AzanService');
          return;
        }
      }

      if (_isPlaying) {
        await stopAzan();
        await Future.delayed(const Duration(milliseconds: 500));
      }

      double volume = prefs.getDouble('azan_volume') ?? 0.8;

      bool isValid = await _validateAudioFile(selectedSound);
      if (!isValid) {
        developer.log('Invalid audio file: $selectedSound, using default', name: 'AzanService');
        await _playAudioFile('default', volume, prayerName, playDuration);
      } else {
        await _playAudioFile(selectedSound, volume, prayerName, playDuration);
      }

      developer.log('✅ Azan started for $prayerName', name: 'AzanService');

    } catch (e) {
      developer.log('❌ Error playing azan: $e', name: 'AzanService');
      _isPlaying = false;
      _currentlyPlaying = null;
    }
  }

  // Validate audio file exists
  static Future<bool> _validateAudioFile(String soundName) async {
    try {
      String audioPath = 'assets/azan/$soundName.mp3';
      await rootBundle.load(audioPath);
      return true;
    } catch (e) {
      return false;
    }
  }

  // Play audio file
  static Future<void> _playAudioFile(
    String soundName,
    double volume,
    String prayerName,
    Duration duration,
  ) async {
    if (_audioPlayer == null) {
      await initialize();
    }

    await _audioPlayer!.setVolume(volume.clamp(0.0, 1.0));
    _currentlyPlaying = prayerName;

    String audioPath = 'azan/$soundName.mp3';
    await _audioPlayer!.play(AssetSource(audioPath));
    _isPlaying = true;

    _scheduleAutoStop(duration);
    await _triggerVibration();
    await _updateStats(prayerName, soundName);
  }

  // Schedule auto-stop
  static void _scheduleAutoStop(Duration duration) {
    _fadeOutTimer?.cancel();
    _fadeOutTimer = Timer(duration, () async {
      developer.log('Auto-stopping azan after ${duration.inMinutes} minutes', name: 'AzanService');
      await stopAzan();
    });
  }

  // Trigger vibration
  static Future<void> _triggerVibration() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      bool vibrationEnabled = prefs.getBool('vibration_enabled') ?? true;
      
      if (vibrationEnabled && await Vibration.hasVibrator() == true) {
        await Vibration.vibrate(pattern: [0, 500, 200, 500]);
      }
    } catch (e) {
      developer.log('Vibration error: $e', name: 'AzanService');
    }
  }

  // Update playback statistics
  static Future<void> _updateStats(String prayerName, String soundName) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      int count = prefs.getInt('azan_played_count') ?? 0;
      await prefs.setInt('azan_played_count', count + 1);
      await prefs.setString('last_azan_played', prayerName);
      await prefs.setString('last_azan_time', DateTime.now().toIso8601String());
    } catch (e) {
      developer.log('Error updating stats: $e', name: 'AzanService');
    }
  }

  // Stop azan
  static Future<void> stopAzan() async {
    try {
      _fadeOutTimer?.cancel();
      
      if (_audioPlayer != null && _isPlaying) {
        await _audioPlayer!.stop();
      }
      
      _isPlaying = false;
      _currentlyPlaying = null;
      
      developer.log('Azan stopped', name: 'AzanService');
    } catch (e) {
      developer.log('Error stopping azan: $e', name: 'AzanService');
    }
  }

  // Force stop azan
  static Future<void> forceStopAzan() async {
    try {
      _fadeOutTimer?.cancel();
      
      if (_audioPlayer != null) {
        await _audioPlayer!.stop();
        await _audioPlayer!.release();
      }
      
      _isPlaying = false;
      _currentlyPlaying = null;
      
      await Future.delayed(const Duration(milliseconds: 100));
      
      developer.log('Azan force stopped', name: 'AzanService');
    } catch (e) {
      developer.log('Error force stopping azan: $e', name: 'AzanService');
    }
  }

  // Pause azan
  static Future<void> pauseAzan() async {
    try {
      if (_audioPlayer != null && _isPlaying) {
        await _audioPlayer!.pause();
        developer.log('Azan paused', name: 'AzanService');
      }
    } catch (e) {
      developer.log('Error pausing azan: $e', name: 'AzanService');
    }
  }

  // Resume azan
  static Future<void> resumeAzan() async {
    try {
      if (_audioPlayer != null && !_isPlaying) {
        await _audioPlayer!.resume();
        _isPlaying = true;
        developer.log('Azan resumed', name: 'AzanService');
      }
    } catch (e) {
      developer.log('Error resuming azan: $e', name: 'AzanService');
    }
  }

  // ==================== UTILITY METHODS (For Settings/Home Pages) ====================

  // Set volume
  static Future<void> setVolume(double volume) async {
    try {
      if (_audioPlayer != null) {
        await _audioPlayer!.setVolume(volume.clamp(0.0, 1.0));
        final prefs = await SharedPreferences.getInstance();
        await prefs.setDouble('azan_volume', volume);
        developer.log('Volume set to: ${(volume * 100).toInt()}%', name: 'AzanService');
      }
    } catch (e) {
      developer.log('Error setting volume: $e', name: 'AzanService');
    }
  }

  // Get available azan sounds
  static List<Map<String, String>> getAvailableAzanSounds() {
    return [
      {'id': 'default', 'name': 'الأذان الافتراضي', 'name_en': 'Default Azan'},
      {'id': 'makkah', 'name': 'أذان مكة المكرمة', 'name_en': 'Makkah Azan'},
      {'id': 'madinah', 'name': 'أذان المدينة المنورة', 'name_en': 'Madinah Azan'},
      {'id': 'al_aqsa', 'name': 'أذان المسجد الأقصى', 'name_en': 'Al-Aqsa Azan'},
      {'id': 'beautiful_voice', 'name': 'صوت جميل', 'name_en': 'Beautiful Voice'},
    ];
  }

  // Get azan sound display name
  static String getAzanSoundDisplayName(String soundId) {
    final sounds = getAvailableAzanSounds();
    final sound = sounds.firstWhere(
      (s) => s['id'] == soundId,
      orElse: () => {'name': 'الأذان الافتراضي'},
    );
    return sound['name'] ?? 'الأذان الافتراضي';
  }

  // Test play azan
  static Future<void> testPlayAzan(String soundName) async {
    try {
      developer.log('🎵 Testing azan sound: $soundName', name: 'AzanService');
      
      if (!_isInitialized || _audioPlayer == null) {
        await initialize();
      }

      // Stop any current playback
      if (_isPlaying) {
        await stopAzan();
        await Future.delayed(const Duration(milliseconds: 300));
      }

      // Get volume from settings
      final prefs = await SharedPreferences.getInstance();
      double volume = prefs.getDouble('azan_volume') ?? 0.8;

      // Validate audio file
      bool isValid = await _validateAudioFile(soundName);
      if (!isValid) {
        developer.log('❌ Test audio file not found: $soundName', name: 'AzanService');
        throw Exception('Audio file not found: $soundName');
      }

      // Play for 10 seconds only (test)
      await _playAudioFile(soundName, volume, 'Test', const Duration(seconds: 10));

      developer.log('✅ Test azan playing for 10 seconds', name: 'AzanService');
    } catch (e) {
      developer.log('❌ Error testing azan: $e', name: 'AzanService');
      rethrow;
    }
  }

  // Get system diagnostics
  static Future<Map<String, dynamic>> getSystemDiagnostics() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      
      return {
        'is_initialized': _isInitialized,
        'is_playing': _isPlaying,
        'current_prayer': _currentlyPlaying ?? 'None',
        'azan_enabled': prefs.getBool('azan_enabled') ?? true,
        'selected_sound': prefs.getString('selected_azan_sound') ?? 'default',
        'volume': prefs.getDouble('azan_volume') ?? 0.8,
        'total_plays': prefs.getInt('azan_played_count') ?? 0,
        'last_played': prefs.getString('last_azan_played') ?? 'Never',
        'last_time': prefs.getString('last_azan_time') ?? 'Never',
        'audio_player_state': _audioPlayer?.state.toString() ?? 'null',
      };
    } catch (e) {
      developer.log('Error getting diagnostics: $e', name: 'AzanService');
      return {'error': e.toString()};
    }
  }

  // Get current playing status
  static bool get isPlaying => _isPlaying;
  static String? get currentPrayer => _currentlyPlaying;

  // Test audio file (public method)
  static Future<bool> testAudioFile(String soundName) async {
    return await _validateAudioFile(soundName);
  }

  // Test all audio files
  static Future<Map<String, bool>> testAllAudioFiles() async {
    developer.log('🧪 Testing all audio files', name: 'AzanService');
    final results = <String, bool>{};
    final sounds = getAvailableAzanSounds();
    
    for (final sound in sounds) {
      final soundId = sound['id'] ?? '';
      if (soundId.isNotEmpty) {
        results[soundId] = await _validateAudioFile(soundId);
      }
    }
    
    developer.log('✅ Audio file test results: $results', name: 'AzanService');
    return results;
  }

  // Cleanup method
  static Future<void> dispose() async {
    await forceStopAzan();
    await _disposePlayer();
    _isInitialized = false;
  }
}