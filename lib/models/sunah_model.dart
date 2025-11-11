// models/sunnah_models.dart

enum SunnahCategory {
  beforeFajr,
  afterFajr,
  beforeDhuhr,
  afterDhuhr,
  beforeAsr,
  afterAsr,
  beforeMaghrib,
  afterMaghrib,
  beforeIsha,
  afterIsha,
  nightTime,
  general
}

enum SunnahType {
  dhikr,
  prayer,
  dua,
  reading,
  practice
}

class SunnahItem {
  final String id;
  final String title;
  final String description;
  final String arabicText;
  final String transliteration;
  final String translation;
  final SunnahCategory category;
  final SunnahType type;
  final int priority; // 1-5, 1 being highest priority
  final String source; // Hadith reference
  final bool isActive;
  final DateTime? createdAt;

  const SunnahItem({
    required this.id,
    required this.title,
    required this.description,
    required this.arabicText,
    required this.transliteration,
    required this.translation,
    required this.category,
    required this.type,
    this.priority = 3,
    required this.source,
    this.isActive = true,
    this.createdAt,
  });

  factory SunnahItem.fromJson(Map<String, dynamic> json) {
    return SunnahItem(
      id: json['id'] ?? '',
      title: json['title'] ?? '',
      description: json['description'] ?? '',
      arabicText: json['arabicText'] ?? '',
      transliteration: json['transliteration'] ?? '',
      translation: json['translation'] ?? '',
      category: SunnahCategory.values.firstWhere(
        (e) => e.toString() == json['category'],
        orElse: () => SunnahCategory.general,
      ),
      type: SunnahType.values.firstWhere(
        (e) => e.toString() == json['type'],
        orElse: () => SunnahType.dhikr,
      ),
      priority: json['priority'] ?? 3,
      source: json['source'] ?? '',
      isActive: json['isActive'] ?? true,
      createdAt: json['createdAt'] != null 
          ? DateTime.parse(json['createdAt']) 
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'arabicText': arabicText,
      'transliteration': transliteration,
      'translation': translation,
      'category': category.toString(),
      'type': type.toString(),
      'priority': priority,
      'source': source,
      'isActive': isActive,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  SunnahItem copyWith({
    String? id,
    String? title,
    String? description,
    String? arabicText,
    String? transliteration,
    String? translation,
    SunnahCategory? category,
    SunnahType? type,
    int? priority,
    String? source,
    bool? isActive,
    DateTime? createdAt,
  }) {
    return SunnahItem(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      arabicText: arabicText ?? this.arabicText,
      transliteration: transliteration ?? this.transliteration,
      translation: translation ?? this.translation,
      category: category ?? this.category,
      type: type ?? this.type,
      priority: priority ?? this.priority,
      source: source ?? this.source,
      isActive: isActive ?? this.isActive,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}

class SunnahTimeSlot {
  final SunnahCategory category;
  final String displayName;
  final String arabicName;
  final List<SunnahItem> items;
  final bool isCurrentTime;
  final DateTime? startTime;
  final DateTime? endTime;

  const SunnahTimeSlot({
    required this.category,
    required this.displayName,
    required this.arabicName,
    required this.items,
    this.isCurrentTime = false,
    this.startTime,
    this.endTime,
  });

  SunnahTimeSlot copyWith({
    SunnahCategory? category,
    String? displayName,
    String? arabicName,
    List<SunnahItem>? items,
    bool? isCurrentTime,
    DateTime? startTime,
    DateTime? endTime,
  }) {
    return SunnahTimeSlot(
      category: category ?? this.category,
      displayName: displayName ?? this.displayName,
      arabicName: arabicName ?? this.arabicName,
      items: items ?? this.items,
      isCurrentTime: isCurrentTime ?? this.isCurrentTime,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
    );
  }
}