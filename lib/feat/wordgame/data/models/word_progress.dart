class WordProgress {
  const WordProgress({
    required this.wordId,
    required this.updatedAt,
    this.box = 0,
    this.correct = 0,
    this.wrong = 0,
    this.dueAt,
    this.lastSeenAt,
    this.masteredAt,
  });

  factory WordProgress.fromJson(Map<String, dynamic> json) {
    return WordProgress(
      wordId: json['id'] as String,
      box: (json['box'] as num?)?.toInt() ?? 0,
      correct: (json['correct'] as num?)?.toInt() ?? 0,
      wrong: (json['wrong'] as num?)?.toInt() ?? 0,
      dueAt: _parse(json['due']),
      lastSeenAt: _parse(json['seen']),
      masteredAt: _parse(json['mastered']),
      updatedAt: _parse(json['updated']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  factory WordProgress.fromRow(Map<String, dynamic> row) {
    return WordProgress(
      wordId: row['word_id'] as String,
      box: (row['box'] as num?)?.toInt() ?? 0,
      correct: (row['correct_count'] as num?)?.toInt() ?? 0,
      wrong: (row['wrong_count'] as num?)?.toInt() ?? 0,
      dueAt: _parse(row['due_at']),
      lastSeenAt: _parse(row['last_seen_at']),
      masteredAt: _parse(row['mastered_at']),
      updatedAt:
          _parse(row['updated_at']) ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }

  static const int maxBox = 5;

  static const List<Duration> intervals = [
    Duration.zero,
    Duration(days: 1),
    Duration(days: 2),
    Duration(days: 4),
    Duration(days: 7),
    Duration(days: 14),
  ];

  final String wordId;
  final int box;
  final int correct;
  final int wrong;
  final DateTime? dueAt;
  final DateTime? lastSeenAt;
  final DateTime? masteredAt;
  final DateTime updatedAt;

  bool get isMastered => box >= maxBox;

  bool get isFresh => box == 0 && correct == 0 && wrong == 0;

  bool isDue(DateTime now) {
    if (isFresh) return false;
    final due = dueAt;
    return due == null || !due.isAfter(now);
  }

  WordProgress answered({required bool right, required DateTime now}) {
    final nextBox = right
        ? (box + 1 > maxBox ? maxBox : box + 1)
        : (box >= 2 ? box - 2 : 0);
    return WordProgress(
      wordId: wordId,
      box: nextBox,
      correct: correct + (right ? 1 : 0),
      wrong: wrong + (right ? 0 : 1),
      dueAt: now.add(right ? intervals[nextBox] : Duration.zero),
      lastSeenAt: now,
      masteredAt: nextBox >= maxBox ? (masteredAt ?? now) : masteredAt,
      updatedAt: now,
    );
  }

  WordProgress seen({required DateTime now}) {
    return WordProgress(
      wordId: wordId,
      box: box,
      correct: correct,
      wrong: wrong,
      dueAt: dueAt ?? now,
      lastSeenAt: now,
      masteredAt: masteredAt,
      updatedAt: now,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': wordId,
    'box': box,
    'correct': correct,
    'wrong': wrong,
    'due': dueAt?.toUtc().toIso8601String(),
    'seen': lastSeenAt?.toUtc().toIso8601String(),
    'mastered': masteredAt?.toUtc().toIso8601String(),
    'updated': updatedAt.toUtc().toIso8601String(),
  };

  Map<String, dynamic> toRow(String userId) => {
    'user_id': userId,
    'word_id': wordId,
    'box': box,
    'correct_count': correct,
    'wrong_count': wrong,
    'due_at': dueAt?.toUtc().toIso8601String(),
    'last_seen_at': lastSeenAt?.toUtc().toIso8601String(),
    'mastered_at': masteredAt?.toUtc().toIso8601String(),
    'updated_at': updatedAt.toUtc().toIso8601String(),
  };

  static DateTime? _parse(Object? value) {
    if (value is! String || value.isEmpty) return null;
    return DateTime.tryParse(value)?.toLocal();
  }
}
