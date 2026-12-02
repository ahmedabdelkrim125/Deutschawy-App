enum VocabularyKind { word, dailyPhrase }

enum VocabularyLanguage {
  arabic('ar'),
  german('de'),
  english('en');

  const VocabularyLanguage(this.code);

  final String code;

  static VocabularyLanguage fromCode(String code) =>
      VocabularyLanguage.values.firstWhere((language) => language.code == code);
}

enum VocabMastery { newCard, learning, reviewing, mastered }

class VocabEntry {
  const VocabEntry({
    required this.id,
    required this.text,
    required this.level,
    required this.kind,
    required this.sourceLanguage,
    required this.translations,
    int reminderEveryDays = 0,
    int? reminderEveryMinutes,
    required this.nextReminderAt,
    required this.createdAt,
    this.srsRepetitions = 0,
    this.srsIntervalMinutes = 0,
    this.srsEaseFactor = 2.5,
    this.srsLapses = 0,
    this.correctStreak = 0,
    this.nextReviewAt,
    this.lastReviewedAt,
  }) : reminderEveryMinutes = reminderEveryMinutes ?? (reminderEveryDays * 1440);

  final String id;
  final String text;
  final String level;
  final VocabularyKind kind;
  final VocabularyLanguage sourceLanguage;
  final Map<String, String> translations;
  final int reminderEveryMinutes;
  final DateTime? nextReminderAt;
  final DateTime createdAt;

  // Anki-style Spaced Repetition (SM-2) fields
  final int srsRepetitions;
  final int srsIntervalMinutes;
  final double srsEaseFactor;
  final int srsLapses;
  final int correctStreak;
  final DateTime? nextReviewAt;
  final DateTime? lastReviewedAt;

  int get reminderEveryDays {
    if (reminderEveryMinutes <= 0) return 0;
    if (reminderEveryMinutes % 1440 == 0) {
      return reminderEveryMinutes ~/ 1440;
    }
    return (reminderEveryMinutes / 1440).ceil();
  }

  String? get germanText => sourceLanguage == VocabularyLanguage.german
      ? text
      : translations[VocabularyLanguage.german.code];

  VocabMastery get mastery {
    if (srsRepetitions == 0 && lastReviewedAt == null) {
      return VocabMastery.newCard;
    }
    if (srsIntervalMinutes >= 7 * 1440 && srsRepetitions >= 3) {
      return VocabMastery.mastered;
    }
    if (srsIntervalMinutes >= 1440 && srsRepetitions >= 1) {
      return VocabMastery.reviewing;
    }
    return VocabMastery.learning;
  }

  bool isDueForReview(DateTime now) {
    if (nextReviewAt == null) return true;
    return !nextReviewAt!.isAfter(now);
  }

  VocabEntry copyWith({
    Map<String, String>? translations,
    int? reminderEveryMinutes,
    DateTime? nextReminderAt,
    bool clearNextReminder = false,
    int? srsRepetitions,
    int? srsIntervalMinutes,
    double? srsEaseFactor,
    int? srsLapses,
    int? correctStreak,
    DateTime? nextReviewAt,
    bool clearNextReview = false,
    DateTime? lastReviewedAt,
  }) {
    return VocabEntry(
      id: id,
      text: text,
      level: level,
      kind: kind,
      sourceLanguage: sourceLanguage,
      translations: translations ?? this.translations,
      reminderEveryMinutes: reminderEveryMinutes ?? this.reminderEveryMinutes,
      nextReminderAt: clearNextReminder
          ? null
          : (nextReminderAt ?? this.nextReminderAt),
      createdAt: createdAt,
      srsRepetitions: srsRepetitions ?? this.srsRepetitions,
      srsIntervalMinutes: srsIntervalMinutes ?? this.srsIntervalMinutes,
      srsEaseFactor: srsEaseFactor ?? this.srsEaseFactor,
      srsLapses: srsLapses ?? this.srsLapses,
      correctStreak: correctStreak ?? this.correctStreak,
      nextReviewAt: clearNextReview
          ? null
          : (nextReviewAt ?? this.nextReviewAt),
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'level': level,
    'kind': kind.name,
    'sourceLanguage': sourceLanguage.code,
    'translations': translations,
    'reminderEveryDays': reminderEveryDays,
    'reminderEveryMinutes': reminderEveryMinutes,
    'nextReminderAt': nextReminderAt?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
    'srsRepetitions': srsRepetitions,
    'srsIntervalMinutes': srsIntervalMinutes,
    'srsEaseFactor': srsEaseFactor,
    'srsLapses': srsLapses,
    'correctStreak': correctStreak,
    'nextReviewAt': nextReviewAt?.toIso8601String(),
    'lastReviewedAt': lastReviewedAt?.toIso8601String(),
  };

  factory VocabEntry.fromJson(Map<String, dynamic> json) {
    final legacyDays = json['reminderEveryDays'] as int? ?? 0;
    final minutes = json['reminderEveryMinutes'] as int? ?? (legacyDays * 1440);
    return VocabEntry(
      id: json['id'] as String,
      text: json['text'] as String,
      level: json['level'] as String,
      kind: VocabularyKind.values.byName(json['kind'] as String),
      sourceLanguage: VocabularyLanguage.fromCode(
        json['sourceLanguage'] as String,
      ),
      translations: Map<String, String>.from(
        json['translations'] as Map? ?? const {},
      ),
      reminderEveryMinutes: minutes,
      nextReminderAt: DateTime.tryParse(json['nextReminderAt'] as String? ?? ''),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      srsRepetitions: json['srsRepetitions'] as int? ?? 0,
      srsIntervalMinutes: json['srsIntervalMinutes'] as int? ?? 0,
      srsEaseFactor: (json['srsEaseFactor'] as num?)?.toDouble() ?? 2.5,
      srsLapses: json['srsLapses'] as int? ?? 0,
      correctStreak: json['correctStreak'] as int? ?? 0,
      nextReviewAt: DateTime.tryParse(json['nextReviewAt'] as String? ?? ''),
      lastReviewedAt: DateTime.tryParse(
        json['lastReviewedAt'] as String? ?? '',
      ),
    );
  }
}
