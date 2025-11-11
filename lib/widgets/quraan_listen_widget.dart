// quraan_listen_widget.dart - FIXED VERSION
// Fixes: Background audio playback, proper audio session management

import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'dart:async';

class QuraanListenWidget extends StatefulWidget {
  const QuraanListenWidget({super.key});

  @override
  State<QuraanListenWidget> createState() => _QuraanListenWidgetState();
}

class _QuraanListenWidgetState extends State<QuraanListenWidget>
    with AutomaticKeepAliveClientMixin {
  
  // FIXED: Keep state alive for background playback
  @override
  bool get wantKeepAlive => true;

  bool isPlaying = false;
  bool isLoading = false;
  String? currentStationId;
  String? currentReciter;
  String? currentUrl;
  List<Map<String, dynamic>> stations = [];
  List<Map<String, dynamic>> filteredStations = [];
  TextEditingController searchController = TextEditingController();
  
  late AudioPlayer audioPlayer;
  Duration currentPosition = Duration.zero;
  Duration totalDuration = Duration.zero;
  StreamSubscription<PlayerState>? _playerStateSubscription;
  StreamSubscription<Duration>? _positionSubscription;
  StreamSubscription<Duration>? _durationSubscription;

  @override
  void initState() {
    super.initState();
    _initializeAudioPlayer();
    _initializeStations();
  }

  /// FIXED: Initialize audio player with background playback support
  void _initializeAudioPlayer() {
    audioPlayer = AudioPlayer();
    
    // FIXED: Set player mode for background playback
    audioPlayer.setPlayerMode(PlayerMode.mediaPlayer);
    
    // FIXED: Configure audio context for background playback
    audioPlayer.setAudioContext(
      AudioContext(
        android: AudioContextAndroid(
          isSpeakerphoneOn: false,
          stayAwake: true,
          contentType: AndroidContentType.music,
          usageType: AndroidUsageType.media,
          audioFocus: AndroidAudioFocus.gain,
        ),
        iOS: AudioContextIOS(
          category: AVAudioSessionCategory.playback,
          options: {
            AVAudioSessionOptions.mixWithOthers,
            AVAudioSessionOptions.duckOthers,
          },
        ),
      ),
    );

    // Setup listeners
    _playerStateSubscription = audioPlayer.onPlayerStateChanged.listen((state) {
      if (mounted) {
        setState(() {
          isPlaying = state == PlayerState.playing;
          isLoading = state == PlayerState.playing && currentPosition == Duration.zero;
        });
      }
    });

    _positionSubscription = audioPlayer.onPositionChanged.listen((position) {
      if (mounted) {
        setState(() {
          currentPosition = position;
        });
      }
    });

    _durationSubscription = audioPlayer.onDurationChanged.listen((duration) {
      if (mounted) {
        setState(() {
          totalDuration = duration;
        });
      }
    });

    // Handle playback completion
    audioPlayer.onPlayerComplete.listen((event) {
      if (mounted) {
        setState(() {
          isPlaying = false;
          currentPosition = Duration.zero;
        });
      }
    });
  }

  /// Initialize Quran stations list
  void _initializeStations() {
    stations = [
      {
         'id': '107',
    'name': 'في ظلال السيرة النبوية - 400 حلقة عن سيرة نبينا محمد ﷺ',
    'name_en': 'Biography of the Prophet Muhammad (PBUH)',
    'category': 'السيرة النبوية',
    'category_en': 'Biography of the Prophet',
    'description': '📖 السيرة كاملة',
    'url': 'https://backup.qurango.net/radio/fi_zilal_alsiyra',
  },

  // ========== رواية قالون عن نافع ==========
  {
    'id': '13',
    'name': 'أحمد الطرابلسي - رواية قالون عن نافع',
    'name_en': 'Ahmad Khader Al-Tarabulsi - Rewayat Qalon A\'n Nafi\'',
    'category': 'رواية قالون عن نافع',
    'category_en': 'Rewayat Qalon A\'n Nafi\'',
    'description': '📖 قالون - أحمد الطرابلسي',
    'url': 'https://backup.qurango.net/radio/ahmad_khader_altarabulsi',
  },
  {
    'id': '26',
    'name': 'الدوكالي محمد العالم - رواية قالون عن نافع',
    'name_en': 'Addokali Mohammad Alalim - Rewaya Qalon A\'n Nafi\'',
    'category': 'رواية قالون عن نافع',
    'category_en': 'Rewayat Qalon A\'n Nafi\'',
    'description': '📖 قالون - الدوكالي',
    'url': 'https://backup.qurango.net/radio/addokali_mohammad_alalim',
  },
  {
    'id': '76',
    'name': 'طارق دعوب - رواية قالون عن نافع',
    'name_en': 'Tareq Abdulgani daawob - Rewaya Qalon A\'n Nafi\'',
    'category': 'رواية قالون عن نافع',
    'category_en': 'Rewayat Qalon A\'n Nafi\'',
    'description': '📖 قالون - طارق دعوب',
    'url': 'https://backup.qurango.net/radio/tareq_abdulgani_daawob',
  },
  {
    'id': '150',
    'name': 'وليد النائحي - رواية قالون عن نافع من طريق أبي نشيط',
    'name_en': 'Waleed Alnaehi - Rewayat Qalon A\'n Nafi\' Men Tariq Abi Nasheet',
    'category': 'رواية قالون عن نافع',
    'category_en': 'Rewayat Qalon A\'n Nafi\'',
    'description': '📖 قالون - وليد النائحي',
    'url': 'https://backup.qurango.net/radio/waleed_alnaehi',
  },

  // ========== رواية ورش عن نافع ==========
  {
    'id': '25',
    'name': 'ابراهيم الدوسري - رواية ورش عن نافع',
    'name_en': 'Ibrahim Aldosari - Rewaya Warsh A\'n Nafi\'',
    'category': 'رواية ورش عن نافع',
    'category_en': 'Rewayat Warsh A\'n Nafi\'',
    'description': '📖 ورش - إبراهيم الدوسري',
    'url': 'https://backup.qurango.net/radio/ibrahim_aldosari',
  },
  {
    'id': '29',
    'name': 'العيون الكوشي - رواية ورش عن نافع',
    'name_en': 'Aloyoon Al-Koshi - Rewaya Warsh A\'n Nafi\'',
    'category': 'رواية ورش عن نافع',
    'category_en': 'Rewayat Warsh A\'n Nafi\'',
    'description': '📖 ورش - العيون الكوشي',
    'url': 'https://backup.qurango.net/radio/aloyoon_alkoshi',
  },
  {
    'id': '32',
    'name': 'القارئ ياسين- رواية ورش عن نافع',
    'name_en': 'Al-Qaria Yassen - Rewaya Warsh A\'n Nafi\'',
    'category': 'رواية ورش عن نافع',
    'category_en': 'Rewayat Warsh A\'n Nafi\'',
    'description': '📖 ورش - ياسين',
    'url': 'https://backup.qurango.net/radio/alqaria_yassen',
  },
  {
    'id': '83',
    'name': 'عبدالباسط عبدالصمد - رواية ورش عن نافع',
    'name_en': 'Abdulbasit Abdulsamad',
    'category': 'رواية ورش عن نافع',
    'category_en': 'Rewayat Warsh A\'n Nafi\'',
    'description': '📖 ورش - عبدالباسط',
    'url': 'https://backup.qurango.net/radio/abdulbasit_abdulsamad_warsh',
  },
  {
    'id': '105',
    'name': 'عمر القزابري - رواية ورش عن نافع',
    'name_en': 'Omar Al-Qazabri - Rewaya Warsh A\'n Nafi\'',
    'category': 'رواية ورش عن نافع',
    'category_en': 'Rewayat Warsh A\'n Nafi\'',
    'description': '📖 ورش - عمر القزابري',
    'url': 'https://backup.qurango.net/radio/omar_alqazabri',
  },
  {
    'id': '124',
    'name': 'محمد عبدالكريم - رواية ورش عن نافع من طريق أبي بكر الأصبهاني',
    'name_en': 'Mohammad Abdullkarem - Rewayat Warsh A\'n Nafi\' Men Tariq Abi Baker Alasbahani',
    'category': 'رواية ورش عن نافع',
    'category_en': 'Rewayat Warsh A\'n Nafi\'',
    'description': '📖 ورش - محمد عبدالكريم',
    'url': 'https://backup.qurango.net/radio/mohammad_abdullkarem_alasbahani',
  },
  {
    'id': '130',
    'name': 'محمود خليل الحصري - رواية ورش عن نافع',
    'name_en': 'Mahmoud Khalil Al-Hussary - Rewaya Warsh A\'n Nafi\'',
    'category': 'رواية ورش عن نافع',
    'category_en': 'Rewayat Warsh A\'n Nafi\'',
    'description': '📖 ورش - الحصري',
    'url': 'https://backup.qurango.net/radio/mahmoud_khalil_alhussary_warsh',
  },

  // ========== روايات أخرى ==========
  {
    'id': '30',
    'name': 'الفاتح محمد الزبير- رواية الدوري عن أبي عمرو',
    'name_en': 'Alfateh Alzubair- Rewayat Aldori A\'n Abi Amr',
    'category': 'روايات اخرى',
    'category_en': 'Other Rewayat',
    'description': '📖 الدوري - الفاتح الزبير',
    'url': 'https://backup.qurango.net/radio/alfateh_alzubair',
  },
  {
    'id': '86',
    'name': 'عبدالرشيد صوفي - رواية السوسي عن أبي عمرو',
    'name_en': 'Abdulrasheed Soufi - Rewayat Assosi A\'n Abi Amr',
    'category': 'روايات اخرى',
    'category_en': 'Other Rewayat',
    'description': '📖 السوسي - عبدالرشيد صوفي',
    'url': 'https://backup.qurango.net/radio/abdulrasheed_soufi_assosi',
  },
  {
    'id': '87',
    'name': 'عبدالرشيد صوفي - رواية خلف عن حمزة',
    'name_en': 'Abdulrasheed Soufi - Rewaya Khalaf A\'n Hamzah',
    'category': 'روايات اخرى',
    'category_en': 'Other Rewayat',
    'description': '📖 خلف - عبدالرشيد صوفي',
    'url': 'https://backup.qurango.net/radio/abdulrasheed_soufi_khalaf',
  },
  {
    'id': '121',
    'name': 'محمد عبدالحكيم العبدالله - رواية البزي وقنبل عن ابن كثير',
    'name_en': 'Mohammad Al-Abdullah- Rewayat Albizi and Qunbol A\'n Ibn Katheer',
    'category': 'روايات اخرى',
    'category_en': 'Other Rewayat',
    'description': '📖 البزي وقنبل - العبدالله',
    'url': 'https://backup.qurango.net/radio/mohammad_alabdullah_albizi',
  },
  {
    'id': '122',
    'name': 'محمد عبدالحكيم العبدالله - رواية الدوري عن الكسائي',
    'name_en': 'Mohammad Al-Abdullah- Rewayat AlDorai A\'n Al-Kisa\'ai',
    'category': 'روايات اخرى',
    'category_en': 'Other Rewayat',
    'description': '📖 الدوري - العبدالله',
    'url': 'https://backup.qurango.net/radio/mohammad_alabdullah_aldorai',
  },
  {
    'id': '127',
    'name': 'محمود الشيمي - رواية الدوري عن الكسائي',
    'name_en': 'Mahmood AlSheimy - Rewayat Aldorai A\'n Al-Kisa\'ai',
    'category': 'روايات اخرى',
    'category_en': 'Other Rewayat',
    'description': '📖 الدوري - محمود الشيمي',
    'url': 'https://backup.qurango.net/radio/mahmood_alsheimy',
  },
  {
    'id': '139',
    'name': 'مفتاح السلطني - رواية ابن ذكوان عن ابن عامر',
    'name_en': 'Muftah Alsaltany - Rewayat Ibn Thakwan A\'n Ibn Amer',
    'category': 'روايات اخرى',
    'category_en': 'Other Rewayat',
    'description': '📖 ابن ذكوان - مفتاح السلطني',
    'url': 'https://qurango.net/radio/muftah_alsaltany_ibn_thakwan_an_ibn_amr',
  },
  {
    'id': '140',
    'name': 'مفتاح السلطني - رواية الدوري عن أبي عمرو',
    'name_en': 'Muftah Alsaltany - Rewayat Aldori A\'n Abi Amr',
    'category': 'روايات اخرى',
    'category_en': 'Other Rewayat',
    'description': '📖 الدوري - مفتاح السلطني',
    'url': 'https://qurango.net/radio/muftah_alsaltany_aldori_an_abi_amr',
  },
  {
    'id': '141',
    'name': 'مفتاح السلطني - رواية الدوري عن الكسائي',
    'name_en': 'Muftah Alsaltany - Rewayat Aldorai A\'n Al-Kisa\'ai',
    'category': 'روايات اخرى',
    'category_en': 'Other Rewayat',
    'description': '📖 الدوري - مفتاح السلطني',
    'url': 'https://qurango.net/radio/muftah_alsaltany_aldorai',
  },
  {
    'id': '153',
    'name': 'ياسر المزروعي - قراءة يعقوب الحضرمي بروايتي رويس وروح',
    'name_en': 'Yasser Al-Mazroyee - Rowis and Rawh A\'n Yakoob Al Hadrami',
    'category': 'روايات اخرى',
    'category_en': 'Other Rewayat',
    'description': '📖 رويس وروح - ياسر المزروعي',
    'url': 'https://backup.qurango.net/radio/yasser_almazroyee',
  },

  // ========== الترجمات ==========
  {
    'id': '36',
    'name': 'ترجمة معاني القرآن الكريم باللغة الأوردية - القارئ عبدالباسط عبدالصمد',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the urdu language - Abdulbasit Abdulsamad',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة أوردية - عبدالباسط',
    'url': 'https://qurango.net/radio/translation_quran_urdu_basit',
  },
  {
    'id': '37',
    'name': 'ترجمة معاني القرآن باللغة الأسبانية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the spanish language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة إسبانية',
    'url': 'https://qurango.net/radio/translation_quran_spanish_afs',
  },
  {
    'id': '38',
    'name': 'ترجمة معاني القرآن باللغة الألبانية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the albanian language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة ألبانية',
    'url': 'https://qurango.net/radio/translation_quran_albanian',
  },
  {
    'id': '39',
    'name': 'ترجمة معاني القرآن باللغة الألمانية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the german language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة ألمانية',
    'url': 'https://qurango.net/radio/translation_quran_german',
  },
  {
    'id': '40',
    'name': 'ترجمة معاني القرآن باللغة الأمازيغية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the tamazight language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة أمازيغية',
    'url': 'https://qurango.net/radio/translation_quran_tamazight',
  },
  {
    'id': '41',
    'name': 'ترجمة معاني القرآن باللغة الأوردية - القارئ عبدالرحمن السديس و سعود الشريم',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the urdu language - Abdulrahman Alsudais and Saud',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة أوردية - السديس والشريم',
    'url': 'https://qurango.net/radio/translation_quran_urdu_sds_shur',
  },
  {
    'id': '42',
    'name': 'ترجمة معاني القرآن باللغة الأوردية - القارئ محمد المنشاوي',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the urdu language - Mohammad alminshawi',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة أوردية - المنشاوي',
    'url': 'https://qurango.net/radio/translation_quran_urdu_minsh',
  },
  {
    'id': '43',
    'name': 'ترجمة معاني القرآن باللغة الإنجليزية - القارئ عبدالباسط عبدالصمد',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the english language - Abdulbasit Abdulsamad',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة إنجليزية - عبدالباسط',
    'url': 'https://qurango.net/radio/translation_quran_english_basit',
  },
  {
    'id': '44',
    'name': 'ترجمة معاني القرآن باللغة الإنجليزية - القارئ عبدالله صفر',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the english language - Abdullah Basfr',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة إنجليزية - عبدالله بصفر',
    'url': 'https://qurango.net/radio/translation_quran_english_bsfr',
  },
  {
    'id': '45',
    'name': 'ترجمة معاني القرآن باللغة الإنجليزية - ترجمة والك- القارئ عبدالباسط عبدالصمد',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the english - walk translation - Abdulbasit Abdul',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة إنجليزية والك - عبدالباسط',
    'url': 'https://qurango.net/radio/translation_quran_english_walk_basit',
  },
  {
    'id': '46',
    'name': 'ترجمة معاني القرآن باللغة البرتغالية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the portuguese language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة برتغالية',
    'url': 'https://qurango.net/radio/translation_quran_portuguese',
  },
  {
    'id': '47',
    'name': 'ترجمة معاني القرآن باللغة البوسنية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the Bosnian language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة بوسنية',
    'url': 'https://qurango.net/radio/translation_quran_bosnia',
  },
  {
    'id': '48',
    'name': 'ترجمة معاني القرآن باللغة التركية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the turkish language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة تركية',
    'url': 'https://qurango.net/radio/translation_quran_turkish',
  },
  {
    'id': '49',
    'name': 'ترجمة معاني القرآن باللغة الصينية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the chinese language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة صينية',
    'url': 'https://qurango.net/radio/translation_quran_chinese',
  },
  {
    'id': '50',
    'name': 'ترجمة معاني القرآن باللغة الفارسية',
    'name_en': 'Translating the meanings of the Noble Qur\'an into Persian',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة فارسية',
    'url': 'https://qurango.net/radio/translation_quran_farsi',
  },
  {
    'id': '51',
    'name': 'ترجمة معاني القرآن باللغة الفرنسية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the french language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة فرنسية',
    'url': 'https://qurango.net/radio/translation_quran_french',
  },
  {
    'id': '52',
    'name': 'ترجمة معاني القرآن باللغة الكردية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the kurdish language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة كردية',
    'url': 'https://qurango.net/radio/translation_quran_kurdish',
  },
  {
    'id': '53',
    'name': 'ترجمة معاني القرآن باللغة المجرية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the hungarian language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة مجرية',
    'url': 'https://qurango.net/radio/translation_quran_hungarian',
  },
  {
    'id': '54',
    'name': 'ترجمة معاني القرآن باللغة اليونانية',
    'name_en': 'Translation of the meanings of the Noble Qur\'an in the greek language',
    'category': 'ترجمة',
    'category_en': 'Translation',
    'description': '🌍 ترجمة يونانية',
    'url': 'https://qurango.net/radio/translation_quran_greek',
  },
{
    'id': '1',
    'name': 'صور من حياة الصحابة',
    'name_en': 'Sahaba Stories',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '📖 قصص الصحابة',
    'url': 'https://backup.qurango.net/radio/sahabah',
  },
  {
    'id': '2',
    'name': 'تراتيل قصيرة متميزة',
    'name_en': 'Amazing short Recitations',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '🎵 تراتيل قصيرة',
    'url': 'https://backup.qurango.net/radio/tarateel',
  },
  {
    'id': '3',
    'name': 'آيات السكينة',
    'name_en': 'Calm Recitations',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '🕊 تلاوات هادئة',
    'url': 'https://backup.qurango.net/radio/sakeenah',
  },
  {
    'id': '4',
    'name': 'القرآن الكريم من القاهرة',
    'name_en': 'Quran Radio - Cairo',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '📻 إذاعة القاهرة',
    'url': 'https://stream.radiojar.com/8s5u5tpdtwzuv',
  },
  {
    'id': '5',
    'name': 'الحرم المكي',
    'name_en': 'Masjid Al Haram Radio',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '🕌 الحرم المكي',
    'url': 'https://stream.radiojar.com/0tpy1h0kxtzuv',
  },
  {
    'id': '8',
    'name': 'سورة البقرة - لعدد من القراء',
    'name_en': 'Surah Al-Baqarah - Many Reciters',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '📖 سورة البقرة',
    'url': 'https://backup.qurango.net/radio/albaqarah',
  },
  {
    'id': '9',
    'name': 'الإذاعة العامة - اذاعة متنوعة لمختلف القراء',
    'name_en': 'Main Radio',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '📻 متنوعة',
    'url': 'https://backup.qurango.net/radio/mix',
  },
  {
    'id': '10',
    'name': 'تلاوات خاشعة',
    'name_en': 'Beautiful Recitations',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '🤲 تلاوات مؤثرة',
    'url': 'https://backup.qurango.net/radio/salma',
  },
  {
    'id': '55',
    'name': 'تكبيرات العيد',
    'name_en': 'EID\'s TAKBEER',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '🎉 تكبيرات العيد',
    'url': 'https://backup.qurango.net/radio/eid',
  },
  {
    'id': '108',
    'name': 'كتاب الاختيارات الفقهية في مسائل العبادات والمعاملات من فتاوى الشيخ الإمام ابن باز -رحمه لله',
    'name_en': 'The Book of Jurisprudential Choices in Issues of Worship and Transactions from the Fatwas of Sheikh',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '📚 فقه ابن باز',
    'url': 'https://backup.qurango.net/radio/alaikhtiarat_alfiqhayh_bin_baz',
  },
  {
    'id': '158',
    'name': 'شهر رمضان المبارك',
    'name_en': 'Ramadan',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '🌙 رمضان',
    'url': 'https://backup.qurango.net/radio/ramadan',
  },
  {
    'id': '159',
    'name': 'فضل صيام ستة من شوال',
    'name_en': 'Fasting six days of Shawwal',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '📅 ستة شوال',
    'url': 'https://backup.qurango.net/radio/SixDaysOfShawwal',
  },
  {
    'id': '160',
    'name': 'يوم عاشوراء',
    'name_en': 'The Day of Ashoora',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '📅 عاشوراء',
    'url': 'https://backup.qurango.net/radio/TheDayofAshoora',
  },
  {
    'id': '161',
    'name': 'عشر ذي الحجة',
    'name_en': '10 days of Dhul Hajjah',
    'category': 'منوعات',
    'category_en': 'Others',
    'description': '📅 عشر ذي الحجة',
    'url': 'https://backup.qurango.net/radio/ten_dhul_hijjah',
  },

  // ========== القراء المشهورون ==========
  {
    'id': '6',
    'name': 'محمد رفعت',
    'name_en': 'Mohamed Refaat',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد رفعت',
    'url': 'https://3vh.liveradiu.com:8000/mohamed-refaat.mp3',
  },
  {
    'id': '11',
    'name': 'أحمد الحواشي',
    'name_en': 'Ahmad Al-Hawashi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أحمد الحواشي',
    'url': 'https://backup.qurango.net/radio/ahmad_alhawashi',
  },
  {
    'id': '12',
    'name': 'أحمد الطرابلسي',
    'name_en': 'Ahmed Al-trabulsi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أحمد الطرابلسي',
    'url': 'https://backup.qurango.net/radio/ahmed_altrabulsi',
  },
  {
    'id': '14',
    'name': 'أحمد بن علي العجمي',
    'name_en': 'Ahmad Al-Ajmy',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أحمد العجمي',
    'url': 'https://backup.qurango.net/radio/ahmad_alajmy',
  },
  {
    'id': '15',
    'name': 'أحمد خليل شاهين',
    'name_en': 'Ahmad Shaheen',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أحمد شاهين',
    'url': 'https://backup.qurango.net/radio/ahmad_shaheen',
  },
  {
    'id': '16',
    'name': 'أحمد ديبان',
    'name_en': 'Ahmad Deban',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أحمد ديبان',
    'url': 'https://backup.qurango.net/radio/ahmad_deban',
  },
  {
    'id': '17',
    'name': 'أحمد صابر',
    'name_en': 'Ahmad Saber',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أحمد صابر',
    'url': 'https://backup.qurango.net/radio/ahmad_saber',
  },
  {
    'id': '18',
    'name': 'أحمد عامر',
    'name_en': 'Ahmed Amer',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أحمد عامر',
    'url': 'https://backup.qurango.net/radio/ahmed_amer',
  },
  {
    'id': '19',
    'name': 'أحمد نعينع',
    'name_en': 'Ahmad Nauina',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أحمد نعينع',
    'url': 'https://backup.qurango.net/radio/ahmad_nauina',
  },
  {
    'id': '22',
    'name': 'أكرم العلاقمي',
    'name_en': 'Akram Alalaqmi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أكرم العلاقمي',
    'url': 'https://backup.qurango.net/radio/akram_alalaqmi',
  },
  {
    'id': '23',
    'name': 'إبراهيم الأخضر',
    'name_en': 'Ibrahim Al-Akdar',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 إبراهيم الأخضر',
    'url': 'https://backup.qurango.net/radio/ibrahim_alakdar',
  },
  {
    'id': '24',
    'name': 'إدريس أبكر',
    'name_en': 'Idrees Abkr',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 إدريس أبكر',
    'url': 'https://backup.qurango.net/radio/idrees_abkr',
  },
  {
    'id': '28',
    'name': 'الزين محمد أحمد',
    'name_en': 'Alzain Mohammad Ahmad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 الزين محمد أحمد',
    'url': 'https://backup.qurango.net/radio/alzain_mohammad_ahmad',
  },
  {
    'id': '35',
    'name': 'بندر بليله',
    'name_en': 'Bandar Balilah',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 بندر بليله',
    'url': 'https://backup.qurango.net/radio/bandar_balilah',
  },
  {
    'id': '56',
    'name': 'توفيق الصايغ',
    'name_en': 'Tawfeeq As-Sayegh',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 توفيق الصايغ',
    'url': 'https://backup.qurango.net/radio/tawfeeq_assayegh',
  },
  {
    'id': '57',
    'name': 'جمال شاكر عبدالله',
    'name_en': 'Jamal Shaker Abdullah',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 جمال شاكر',
    'url': 'https://backup.qurango.net/radio/jamal_shaker_abdullah',
  },
  {
    'id': '58',
    'name': 'جمعان العصيمي',
    'name_en': 'Jamaan Alosaimi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 جمعان العصيمي',
    'url': 'https://backup.qurango.net/radio/jamaan_alosaimi',
  },
  {
    'id': '59',
    'name': 'حاتم فريد الواعر',
    'name_en': 'Abdullah Al-Kandari',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 حاتم فريد الواعر',
    'url': 'https://backup.qurango.net/radio/hatem_fareed_alwaer',
  },
  {
    'id': '60',
    'name': 'خالد الجليل',
    'name_en': 'Khalid Al-Jileel',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 خالد الجليل',
    'url': 'https://backup.qurango.net/radio/khalid_aljileel',
  },
  {
    'id': '61',
    'name': 'خالد القحطاني',
    'name_en': 'Khaled Al-Qahtani',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 خالد القحطاني',
    'url': 'https://backup.qurango.net/radio/khaled_alqahtani',
  },
  {
    'id': '62',
    'name': 'خالد المهنا',
    'name_en': 'Khalid Almohana',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 خالد المهنا',
    'url': 'https://backup.qurango.net/radio/khalid_almohana',
  },
  {
    'id': '63',
    'name': 'خالد عبدالكافي',
    'name_en': 'Khalid Abdulkafi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 خالد عبدالكافي',
    'url': 'https://backup.qurango.net/radio/khalid_abdulkafi',
  },
  {
    'id': '64',
    'name': 'خليفة الطنيجي',
    'name_en': 'Khalifa Altunaiji',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 خليفة الطنيجي',
    'url': 'https://backup.qurango.net/radio/khalifa_altunaiji',
  },
  {
    'id': '65',
    'name': 'زكي داغستاني',
    'name_en': 'Zaki Daghistani',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 زكي داغستاني',
    'url': 'https://backup.qurango.net/radio/zaki_daghistani',
  },
  {
    'id': '66',
    'name': 'سعد الغامدي',
    'name_en': 'Saad Al-Ghamdi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 سعد الغامدي',
    'url': 'https://backup.qurango.net/radio/saad_alghamdi',
  },
  {
    'id': '67',
    'name': 'سعود الشريم',
    'name_en': 'Saud Al-Shuraim',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 سعود الشريم',
    'url': 'https://backup.qurango.net/radio/saud_alshuraim',
  },
  {
    'id': '68',
    'name': 'سهل ياسين',
    'name_en': 'Sahl Yassin',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 سهل ياسين',
    'url': 'https://backup.qurango.net/radio/sahl_yassin',
  },
  {
    'id': '69',
    'name': 'سيد رمضان',
    'name_en': 'Sayeed Ramadan',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 سيد رمضان',
    'url': 'https://backup.qurango.net/radio/sayeed_ramadan',
  },
  {
    'id': '70',
    'name': 'شيخ أبو بكر الشاطري',
    'name_en': 'Shaik Abu Bakr Al Shatri',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أبو بكر الشاطري',
    'url': 'https://backup.qurango.net/radio/shaik_abu_bakr_al_shatri',
  },
  {
    'id': '71',
    'name': 'شيرزاد عبدالرحمن طاهر',
    'name_en': 'Shirazad Taher',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 شيرزاد طاهر',
    'url': 'https://backup.qurango.net/radio/shirazad_taher',
  },
  {
    'id': '72',
    'name': 'صابر عبدالحكم',
    'name_en': 'Saber Abdulhakm',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 صابر عبدالحكم',
    'url': 'https://backup.qurango.net/radio/saber_abdulhakm',
  },
  {
    'id': '73',
    'name': 'صلاح البدير',
    'name_en': 'Salah Albudair',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 صلاح البدير',
    'url': 'https://backup.qurango.net/radio/salah_albudair',
  },
  {
    'id': '74',
    'name': 'صلاح الهاشم',
    'name_en': 'Salah Alhashim',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 صلاح الهاشم',
    'url': 'https://backup.qurango.net/radio/salah_alhashim',
  },
  {
    'id': '75',
    'name': 'صلاح بو خاطر',
    'name_en': 'Slaah Bukhatir',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 صلاح بو خاطر',
    'url': 'https://backup.qurango.net/radio/slaah_bukhatir',
  },
  {
    'id': '77',
    'name': 'عادل الكلباني',
    'name_en': 'Adel Al-Khalbany',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عادل الكلباني',
    'url': 'https://backup.qurango.net/radio/adel_alkhalbany',
  },
  {
    'id': '78',
    'name': 'عادل ريان',
    'name_en': 'Adel Ryyan',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عادل ريان',
    'url': 'https://backup.qurango.net/radio/adel_ryyan',
  },
  {
    'id': '79',
    'name': 'عبدالبارئ الثبيتي',
    'name_en': 'Abdelbari Al-Toubayti',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالباري الثبيتي',
    'url': 'https://backup.qurango.net/radio/abdelbari_altoubayti',
  },
  {
    'id': '80',
    'name': 'عبدالبارئ محمد',
    'name_en': 'Abdulbari Mohammad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالباري محمد',
    'url': 'https://backup.qurango.net/radio/abdulbari_mohammad',
  },
  {
    'id': '81',
    'name': 'عبدالباسط عبدالصمد',
    'name_en': 'Abdulbasit Abdulsamad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالباسط عبدالصمد',
    'url': 'https://backup.qurango.net/radio/abdulbasit_abdulsamad',
  },
  {
    'id': '82',
    'name': 'عبدالباسط عبدالصمد - مجود',
    'name_en': 'Abdulbasit Abdulsamad - Mojawwad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالباسط - مجود',
    'url': 'https://backup.qurango.net/radio/abdulbasit_abdulsamad_mojawwad',
  },
  {
    'id': '84',
    'name': 'عبدالرحمن السديس',
    'name_en': 'Abdulrahman Alsudaes',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالرحمن السديس',
    'url': 'https://backup.qurango.net/radio/abdulrahman_alsudaes',
  },
  {
    'id': '85',
    'name': 'عبدالرحمن الماجد',
    'name_en': 'Abdulrahman Al-Majed',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالرحمن الماجد',
    'url': 'https://backup.qurango.net/radio/abdulrahman_almajed',
  },
  {
    'id': '88',
    'name': 'عبدالعزيز الأحمد',
    'name_en': 'Abdul Aziz Al-Ahmad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالعزيز الأحمد',
    'url': 'https://backup.qurango.net/radio/abdul_aziz_alahmad',
  },
  {
    'id': '89',
    'name': 'عبدالله الخلف',
    'name_en': 'Abdullah Al-Khalaf',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالله الخلف',
    'url': 'https://backup.qurango.net/radio/abdullah_alkhalaf',
  },
  {
    'id': '90',
    'name': 'عبدالله الكندري',
    'name_en': 'Abdullah Al-Kandari',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالله الكندري',
    'url': 'https://backup.qurango.net/radio/abdullah_alkandari',
  },
  {
    'id': '91',
    'name': 'عبدالله المطرود',
    'name_en': 'Abdullah Al-Mattrod',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالله المطرود',
    'url': 'https://backup.qurango.net/radio/abdullah_almattrod',
  },
  {
    'id': '92',
    'name': 'عبدالله الموسى',
    'name_en': 'Abdullah Al-Mousa',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالله الموسى',
    'url': 'https://backup.qurango.net/radio/abdullah_almousa',
  },
  {
    'id': '93',
    'name': 'عبدالله بصفر',
    'name_en': 'Abdullah Basfer',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالله بصفر',
    'url': 'https://backup.qurango.net/radio/abdullah_basfer',
  },
  {
    'id': '94',
    'name': 'عبدالله خياط',
    'name_en': 'Abdullah Khayyat',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالله خياط',
    'url': 'https://backup.qurango.net/radio/abdullah_khayyat',
  },
  {
    'id': '95',
    'name': 'عبدالله عواد الجهني',
    'name_en': 'Abdullah Al-Johany',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالله الجهني',
    'url': 'https://backup.qurango.net/radio/abdullah_aljohany',
  },
  {
    'id': '96',
    'name': 'عبدالمحسن الحارثي',
    'name_en': 'Abdulmohsin Al-Harthy',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالمحسن الحارثي',
    'url': 'https://backup.qurango.net/radio/abdulmohsin_alharthy',
  },
  {
    'id': '97',
    'name': 'عبدالمحسن العبيكان',
    'name_en': 'Abdulmohsin Al-Obaikan',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالمحسن العبيكان',
    'url': 'https://backup.qurango.net/radio/abdulmohsin_alobaikan',
  },
  {
    'id': '98',
    'name': 'عبدالمحسن القاسم',
    'name_en': 'Abdulmohsen Al-Qasim',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالمحسن القاسم',
    'url': 'https://backup.qurango.net/radio/abdulmohsen_alqasim',
  },
  {
    'id': '99',
    'name': 'عبدالهادي أحمد كناكري',
    'name_en': 'Abdulhadi Kanakeri',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالهادي كناكري',
    'url': 'https://backup.qurango.net/radio/abdulhadi_kanakeri',
  },
  {
    'id': '100',
    'name': 'عبدالودود حنيف',
    'name_en': 'Abdulwadood Haneef',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالودود حنيف',
    'url': 'https://backup.qurango.net/radio/abdulwadood_haneef',
  },
  {
    'id': '101',
    'name': 'علي الحذيفي',
    'name_en': 'Ali Alhuthaifi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 علي الحذيفي',
    'url': 'https://backup.qurango.net/radio/ali_alhuthaifi',
  },
  {
    'id': '102',
    'name': 'علي جابر',
    'name_en': 'Ali Jaber',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 علي جابر',
    'url': 'https://backup.qurango.net/radio/ali_jaber',
  },
  {
    'id': '103',
    'name': 'علي حجاج السويسي',
    'name_en': 'Ali Hajjaj Alsouasi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 علي حجاج السويسي',
    'url': 'https://backup.qurango.net/radio/ali_hajjaj_alsouasi',
  },
  {
    'id': '104',
    'name': 'عماد زهير حافظ',
    'name_en': 'Emad Hafez',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عماد زهير حافظ',
    'url': 'https://backup.qurango.net/radio/emad_hafez',
  },
  {
    'id': '106',
    'name': 'فارس عباد',
    'name_en': 'Fares Abbad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 فارس عباد',
    'url': 'https://backup.qurango.net/radio/fares_abbad',
  },
  {
    'id': '109',
    'name': 'ماجد الزامل',
    'name_en': 'Majed Al-Zamil',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 ماجد الزامل',
    'url': 'https://backup.qurango.net/radio/majed_alzamel',
  },
  {
    'id': '110',
    'name': 'ماهر المعيقلي',
    'name_en': 'Maher Al Meaqli',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 ماهر المعيقلي',
    'url': 'https://backup.qurango.net/radio/maher',
  },
  {
    'id': '111',
    'name': 'ماهر شخاشيرو',
    'name_en': 'Maher Shakhashero',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 ماهر شخاشيرو',
    'url': 'https://backup.qurango.net/radio/maher_shakhashero',
  },
  {
    'id': '112',
    'name': 'محمد أيوب 1',
    'name_en': 'Mohammed Ayyub 1',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد أيوب 1',
    'url': 'https://backup.qurango.net/radio/mohammed_ayyub',
  },
  {
    'id': '113',
    'name': 'محمد أيوب 2',
    'name_en': 'Mohammed Ayyub 2',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد أيوب 2',
    'url': 'https://backup.qurango.net/radio/ayyoub2',
  },
  {
    'id': '114',
    'name': 'محمد الطبلاوي',
    'name_en': 'Mohammad Al-Tablaway',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد الطبلاوي',
    'url': 'https://backup.qurango.net/radio/mohammad_altablaway',
  },
  {
    'id': '115',
    'name': 'محمد اللحيدان',
    'name_en': 'Mohammed Al-Lohaidan',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد اللحيدان',
    'url': 'https://backup.qurango.net/radio/mohammed_allohaidan',
  },
  {
    'id': '116',
    'name': 'محمد جبريل',
    'name_en': 'Mohammed Jibreel',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد جبريل',
    'url': 'https://backup.qurango.net/radio/mohammed_jibreel',
  },
  {
    'id': '117',
    'name': 'محمد رشاد الشريف',
    'name_en': 'Mohammad Rashad Alshareef',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد رشاد الشريف',
    'url': 'https://backup.qurango.net/radio/mohammad_rashad_alshareef',
  },
  {
    'id': '118',
    'name': 'محمد صالح عالم شاه',
    'name_en': 'Mohammad Saleh Alim Shah',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد صالح عالم شاه',
    'url': 'https://backup.qurango.net/radio/mohammad_saleh_alim_shah',
  },
  {
    'id': '119',
    'name': 'محمد صديق المنشاوي',
    'name_en': 'Mohammed Siddiq Al-Minshawi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد المنشاوي',
    'url': 'https://backup.qurango.net/radio/mohammed_siddiq_alminshawi',
  },
  {
    'id': '120',
    'name': 'محمد صديق المنشاوي - مجود',
    'name_en': 'Mohammed Siddiq Al-Minshawi - Mojawwad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 المنشاوي - مجود',
    'url': 'https://backup.qurango.net/radio/mohammed_siddiq_alminshawi_mojawwad',
  },
  {
    'id': '123',
    'name': 'محمد عبدالكريم',
    'name_en': 'Mohammad Abdullkarem',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد عبدالكريم',
    'url': 'https://backup.qurango.net/radio/mohammad_abdullkarem',
  },
  {
    'id': '125',
    'name': 'محمد عثمان خان ( من الهند )',
    'name_en': 'Mohammed Osman Khan (from India)',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمد عثمان خان',
    'url': 'https://backup.qurango.net/radio/mohammed_osman_khan',
  },
  {
    'id': '126',
    'name': 'محمود الرفاعي',
    'name_en': 'Mahmood Al rifai',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمود الرفاعي',
    'url': 'https://backup.qurango.net/radio/mahmood_al_rifai',
  },
  {
    'id': '128',
    'name': 'محمود خليل الحصري',
    'name_en': 'Mahmoud Khalil Al-Hussary',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمود خليل الحصري',
    'url': 'https://backup.qurango.net/radio/mahmoud_khalil_alhussary',
  },
  {
    'id': '129',
    'name': 'محمود خليل الحصري - مجود',
    'name_en': 'Mahmoud Khalil AlHussary - Mojawwad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 الحصري - مجود',
    'url': 'https://backup.qurango.net/radio/mahmoud_khalil_alhussary_mojawwad',
  },
  {
    'id': '131',
    'name': 'محمود علي البنا',
    'name_en': 'Mahmoud Ali Albanna',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمود علي البنا',
    'url': 'https://backup.qurango.net/radio/mahmoud_ali_albanna',
  },
  {
    'id': '132',
    'name': 'محمود علي البنا - مجود',
    'name_en': 'Mahmoud Ali Albanna - Mojawwad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 البنا - مجود',
    'url': 'https://backup.qurango.net/radio/mahmoud_ali_albanna_mojawwad',
  },
  {
    'id': '133',
    'name': 'مشاري العفاسي',
    'name_en': 'Mishary Alafasi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 مشاري العفاسي',
    'url': 'https://backup.qurango.net/radio/mishary_alafasi',
  },
  {
    'id': '134',
    'name': 'مصطفى إسماعيل',
    'name_en': 'Mustafa Ismail',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 مصطفى إسماعيل',
    'url': 'https://backup.qurango.net/radio/mustafa_ismail',
  },
  {
    'id': '135',
    'name': 'مصطفى اللاهوني',
    'name_en': 'Mustafa Al-Lahoni',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 مصطفى اللاهوني',
    'url': 'https://backup.qurango.net/radio/mustafa_allahoni',
  },
  {
    'id': '136',
    'name': 'مصطفى رعد العزاوي',
    'name_en': 'Mustafa raad Alazawy',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 مصطفى رعد العزاوي',
    'url': 'https://backup.qurango.net/radio/mustafa_raad_alazawy',
  },
  {
    'id': '137',
    'name': 'معيض الحارثي',
    'name_en': 'Moeedh Alharthi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 معيض الحارثي',
    'url': 'https://backup.qurango.net/radio/moeedh_alharthi',
  },
  {
    'id': '138',
    'name': 'مفتاح السلطني',
    'name_en': 'Muftah Alsaltany',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 مفتاح السلطني',
    'url': 'https://qurango.net/radio/muftah_alsaltany',
  },
  {
    'id': '142',
    'name': 'موسى بلال',
    'name_en': 'Mousa Bilal',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 موسى بلال',
    'url': 'https://qurango.net/radio/mousa_bilal',
  },
  {
    'id': '143',
    'name': 'ناصر العصفور',
    'name_en': 'Nasser Alosfor',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 ناصر العصفور',
    'url': 'https://qurango.net/radio/nasser_alosfor',
  },
  {
    'id': '144',
    'name': 'ناصر القطامي',
    'name_en': 'Nasser Alqatami',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 ناصر القطامي',
    'url': 'https://backup.qurango.net/radio/nasser_alqatami',
  },
  {
    'id': '145',
    'name': 'ناصر الماجد',
    'name_en': 'Nasser Almajed',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 ناصر الماجد',
    'url': 'https://backup.qurango.net/radio/nasser_almajed',
  },
  {
    'id': '146',
    'name': 'نبيل الرفاعي',
    'name_en': 'Nabil Al Rifay',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 نبيل الرفاعي',
    'url': 'https://backup.qurango.net/radio/nabil_al_rifay',
  },
  {
    'id': '147',
    'name': 'نعمة الحسان',
    'name_en': 'Neamah Al-Hassan',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 نعمة الحسان',
    'url': 'https://backup.qurango.net/radio/neamah_alhassan',
  },
  {
    'id': '148',
    'name': 'هاني الرفاعي',
    'name_en': 'Hani Arrifai',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 هاني الرفاعي',
    'url': 'https://backup.qurango.net/radio/hani_arrifai',
  },
  {
    'id': '149',
    'name': 'هيثم الجدعاني',
    'name_en': 'Hitham Aljadani',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 هيثم الجدعاني',
    'url': 'https://backup.qurango.net/radio/hitham_aljadani',
  },
  {
    'id': '151',
    'name': 'ياسر الدوسري',
    'name_en': 'Yasser Al-Dosari',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 ياسر الدوسري',
    'url': 'https://backup.qurango.net/radio/yasser_aldosari',
  },
  {
    'id': '152',
    'name': 'ياسر القرشي',
    'name_en': 'Yasser Al-Qurashi',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 ياسر القرشي',
    'url': 'https://qurango.net/radio/yasser_alqurashi',
  },
  {
    'id': '154',
    'name': 'يحيى حوا',
    'name_en': 'Yahya Hawwa',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 يحيى حوا',
    'url': 'https://backup.qurango.net/radio/yahya_hawwa',
  },
  {
    'id': '155',
    'name': 'يوسف الشويعي',
    'name_en': 'Yousef Alshoaey',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 يوسف الشويعي',
    'url': 'https://backup.qurango.net/radio/yousef_alshoaey',
  },
  {
    'id': '156',
    'name': 'يوسف بن نوح أحمد',
    'name_en': 'Yousef Bin Noah Ahmad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 يوسف بن نوح أحمد',
    'url': 'https://backup.qurango.net/radio/yousef_bin_noah_ahmad',
  },
  {
    'id': '157',
    'name': 'عبدالرحمن الشحات',
    'name_en': 'Abdurrahman Alshahhat',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالرحمن الشحات',
    'url': 'https://backup.qurango.net/radio/a_alshahhat',
  },
  {
    'id': '162',
    'name': 'عبدالفتاح الشعشاعي',
    'name_en': 'Abdel-Fattah Chachaei',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 عبدالفتاح الشعشاعي',
    'url': 'https://3vh.liveradiu.com:8000/abdelfattah-chachaei.mp3',
  },
  {
    'id': '163',
    'name': 'أبو العينين شعيشع',
    'name_en': 'Abu Al-Anin Shaisha',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 أبو العينين شعيشع',
    'url': 'https://3vh.liveradiu.com:8000/abu-al-anin-shaisha.mp3',
  },
  {
    'id': '164',
    'name': 'محمود عبد الحكم',
    'name_en': 'Mahmoud Abdel Hakam',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 محمود عبد الحكم',
    'url': 'https://3vh.liveradiu.com:8000/mahmoud-abdel-hakam.mp3',
  },
  {
    'id': '165',
    'name': 'شعبان الصياد',
    'name_en': 'Shaaban Al-Sayyad',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 شعبان الصياد',
    'url': 'https://3vh.liveradiu.com:8000/shaaban-al-sayyad.mp3',
  },
  {
    'id': '166',
    'name': 'الشحات محمد أنور',
    'name_en': 'Shahat Muhammad Anwar',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 الشحات محمد أنور',
    'url': 'https://3vh.liveradiu.com:8000/shahat-muhammad-anwar.mp3',
  },
  {
    'id': '167',
    'name': 'سيد سعيد',
    'name_en': 'Syd Said',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 سيد سعيد',
    'url': 'https://3vh.liveradiu.com:8000/syd-said.mp3',
  },
  {
    'id': '168',
    'name': 'طه الفشني',
    'name_en': 'Taha Al-Fashni',
    'category': 'قرآن كريم',
    'category_en': 'Quran',
    'description': '🎙 طه الفشني',
    'url': 'https://3vh.liveradiu.com:8000/taha-al-fashni.mp3',
  },

  // ========== التفسير ==========
  {
    'id': '7',
    'name': 'تفسير القرآن الكريم',
    'name_en': 'Quran Tafseer',
    'category': 'تفسير',
    'category_en': 'Tafseer',
    'description': '📚 تفسير القرآن',
    'url': 'https://backup.qurango.net/radio/tafseer',
  },
  {
    'id': '34',
    'name': 'المختصر في تفسير القرآن الكريم',
    'name_en': 'Tafseer - Short Version',
    'category': 'تفسير',
    'category_en': 'Tafseer',
    'description': '📚 تفسير مختصر',
    'url': 'https://backup.qurango.net/radio/mukhtasartafsir',
  },

  // ========== الأذكار ==========
  {
    'id': '20',
    'name': 'أذكار الصباح',
    'name_en': 'Morning Adhkar',
    'category': 'أذكار',
    'category_en': 'Adhkar',
    'description': '🌅 أذكار الصباح',
    'url': 'https://backup.qurango.net/radio/athkar_sabah',
  },
  {
    'id': '21',
    'name': 'أذكار المساء',
    'name_en': 'Evening Adhkar',
    'category': 'أذكار',
    'category_en': 'Adhkar',
    'description': '🌆 أذكار المساء',
    'url': 'https://backup.qurango.net/radio/athkar_masa',
  },

  // ========== الرقية الشرعية ==========
  {
    'id': '27',
    'name': 'الرقية الشرعية',
    'name_en': 'ROQYAH',
    'category': 'الرقية الشرعية',
    'category_en': 'ROQYAH',
    'description': '🤲 الرقية الشرعية',
    'url': 'https://backup.qurango.net/radio/roqiah',
  },

  // ========== الفتاوى ==========
  {
    'id': '31',
    'name': 'الفتاوى',
    'name_en': 'FATAWA',
    'category': 'فتاوى',
    'category_en': 'Fatwas',
    'description': '📋 الفتاوى',
    'url': 'https://backup.qurango.net/radio/fatwa',
  },

  // ========== السيرة النبوية ==========
  {
    'id': '33',
    'name': 'المختصر في السيرة النبوية - حلقات مختصرة عن سيرة نبيّنا محمد ﷺ',
    'name_en': 'Brief of the biography of the Prophet Muhammad (PBUH)',
    'category': 'السيرة النبوية',
    'category_en': 'Biography of the Prophet',
    'description': '📖 السيرة مختصرة',
    'url': 'https://backup.qurango.net/radio/almukhtasar_fi_alsiyra',},
    ];

    filteredStations = List.from(stations);
  }

  /// Play selected station
  Future<void> playStation(Map<String, dynamic> station) async {
    try {
      setState(() {
        isLoading = true;
      });

      // Stop current playback
      if (isPlaying) {
        await audioPlayer.stop();
      }

      // FIXED: Play with UrlSource for streaming
      await audioPlayer.play(UrlSource(station['url']));
      
      setState(() {
        currentStationId = station['id'];
        currentReciter = station['name'];
        currentUrl = station['url'];
        isPlaying = true;
        isLoading = false;
      });

      print('✅ Playing: ${station['name']}');

    } catch (e) {
      print('❌ Error playing station: $e');
      setState(() {
        isLoading = false;
        isPlaying = false;
      });
      
      // Show error to user
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('خطأ في التشغيل. يرجى المحاولة مرة أخرى'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  /// Stop playback
  Future<void> stopPlayback() async {
    try {
      await audioPlayer.stop();
      setState(() {
        isPlaying = false;
        currentStationId = null;
        currentReciter = null;
        currentUrl = null;
        currentPosition = Duration.zero;
      });
    } catch (e) {
      print('Error stopping playback: $e');
    }
  }

  /// Pause/Resume playback
  Future<void> togglePlayPause() async {
    try {
      if (isPlaying) {
        await audioPlayer.pause();
      } else {
        await audioPlayer.resume();
      }
    } catch (e) {
      print('Error toggling playback: $e');
    }
  }

  /// Search stations
  void searchStations(String query) {
    setState(() {
      if (query.isEmpty) {
        filteredStations = List.from(stations);
      } else {
        filteredStations = stations.where((station) {
          return station['name'].toLowerCase().contains(query.toLowerCase()) ||
              station['name_en'].toLowerCase().contains(query.toLowerCase()) ||
              station['category'].toLowerCase().contains(query.toLowerCase());
        }).toList();
      }
    });
  }

  @override
  void dispose() {
    _playerStateSubscription?.cancel();
    _positionSubscription?.cancel();
    _durationSubscription?.cancel();
    searchController.dispose();
    audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // Required for AutomaticKeepAliveClientMixin
    
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B2A),
      body: Column(
        children: [
          // Search bar
          Container(
            padding: const EdgeInsets.all(16),
            child: TextField(
              controller: searchController,
              onChanged: searchStations,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'ابحث عن قارئ...',
                hintStyle: TextStyle(color: Colors.white.withOpacity(0.5)),
                prefixIcon: const Icon(Icons.search, color: Color(0xFF00C853)),
                filled: true,
                fillColor: Colors.white.withOpacity(0.1),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Current playing info
          if (currentReciter != null)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    const Color(0xFF00C853).withOpacity(0.2),
                    Colors.transparent,
                  ],
                ),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: const Color(0xFF00C853).withOpacity(0.3),
                ),
              ),
              child: Column(
                children: [
                  Text(
                    'جاري التشغيل',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    currentReciter!,
                    style: const TextStyle(
                      color: Color(0xFF00C853),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      IconButton(
                        icon: Icon(
                          isPlaying ? Icons.pause_circle_filled : Icons.play_circle_filled,
                          size: 48,
                          color: const Color(0xFF00C853),
                        ),
                        onPressed: isLoading ? null : togglePlayPause,
                      ),
                      const SizedBox(width: 16),
                      IconButton(
                        icon: const Icon(
                          Icons.stop_circle,
                          size: 48,
                          color: Colors.red,
                        ),
                        onPressed: stopPlayback,
                      ),
                    ],
                  ),
                  if (isLoading)
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: CircularProgressIndicator(
                        color: Color(0xFF00C853),
                        strokeWidth: 2,
                      ),
                    ),
                ],
              ),
            ),

          // Stations list
          Expanded(
            child: filteredStations.isEmpty
                ? Center(
                    child: Text(
                      'لا توجد نتائج',
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.5),
                        fontSize: 16,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: filteredStations.length,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemBuilder: (context, index) {
                      final station = filteredStations[index];
                      final isCurrentStation = station['id'] == currentStationId;

                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          gradient: isCurrentStation
                              ? LinearGradient(
                                  colors: [
                                    const Color(0xFF00C853).withOpacity(0.3),
                                    const Color(0xFF00C853).withOpacity(0.1),
                                  ],
                                )
                              : null,
                          color: isCurrentStation
                              ? null
                              : Colors.white.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isCurrentStation
                                ? const Color(0xFF00C853)
                                : Colors.white.withOpacity(0.1),
                            width: isCurrentStation ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          leading: Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: LinearGradient(
                                colors: [
                                  const Color(0xFF00C853),
                                  const Color(0xFF4CAF50),
                                ],
                              ),
                            ),
                            child: Icon(
                              isCurrentStation && isPlaying
                                  ? Icons.volume_up
                                  : Icons.play_arrow,
                              color: Colors.white,
                            ),
                          ),
                          title: Text(
                            station['name'],
                            style: TextStyle(
                              color: isCurrentStation
                                  ? const Color(0xFF00C853)
                                  : Colors.white,
                              fontWeight: isCurrentStation
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                          subtitle: Text(
                            station['category'],
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.5),
                              fontSize: 12,
                            ),
                          ),
                          trailing: isCurrentStation && isPlaying
                              ? const SizedBox(
                                  width: 24,
                                  height: 24,
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF00C853),
                                    strokeWidth: 2,
                                  ),
                                )
                              : null,
                          onTap: () => playStation(station),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}