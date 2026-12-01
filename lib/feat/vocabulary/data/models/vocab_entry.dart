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

class VocabEntry {
  const VocabEntry({
    required this.id,
    required this.text,
    required this.level,
    required this.kind,
    required this.sourceLanguage,
    required this.translations,
    required this.reminderEveryDays,
    required this.nextReminderAt,
    required this.createdAt,
  });

  final String id;
  final String text;
  final String level;
  final VocabularyKind kind;
  final VocabularyLanguage sourceLanguage;
  final Map<String, String> translations;
  final int reminderEveryDays;
  final DateTime? nextReminderAt;
  final DateTime createdAt;

  VocabEntry copyWith({
    Map<String, String>? translations,
    DateTime? nextReminderAt,
  }) {
    return VocabEntry(
      id: id,
      text: text,
      level: level,
      kind: kind,
      sourceLanguage: sourceLanguage,
      translations: translations ?? this.translations,
      reminderEveryDays: reminderEveryDays,
      nextReminderAt: nextReminderAt ?? this.nextReminderAt,
      createdAt: createdAt,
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
    'nextReminderAt': nextReminderAt?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory VocabEntry.fromJson(Map<String, dynamic> json) => VocabEntry(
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
    reminderEveryDays: json['reminderEveryDays'] as int? ?? 0,
    nextReminderAt: DateTime.tryParse(json['nextReminderAt'] as String? ?? ''),
    createdAt:
        DateTime.tryParse(json['createdAt'] as String? ?? '') ??
        DateTime.fromMillisecondsSinceEpoch(0),
  );
}
