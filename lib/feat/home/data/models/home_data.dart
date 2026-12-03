import 'course_model.dart';

String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

DateTime parseDayKey(String key) {
  final p = key.split('-');
  return DateTime(int.parse(p[0]), int.parse(p[1]), int.parse(p[2]));
}

class HomeData {
  const HomeData({
    this.name = '',
    this.courses = const [],
    this.savedVocabularyCount = 0,
    this.minutesByDay = const {},
    this.lecturesByDay = const {},
    this.streak = 0,
    this.bestStreak = 0,
    this.streakShields = 0,
    this.lastActive = '',
    this.knownWords = const [],
    this.wordCursor = 0,
    this.reviewDate = '',
    this.reviewedToday = 0,
    this.lectureDoneDate = '',
    this.quizDoneDate = '',
    this.badges = const [],
  });

  final String name;
  final List<CourseModel> courses;
  final int savedVocabularyCount;
  final Map<String, int> minutesByDay;
  final Map<String, int> lecturesByDay;
  final int streak;
  final int bestStreak;
  final int streakShields;
  final String lastActive;
  final List<String> knownWords;
  final int wordCursor;
  final String reviewDate;
  final int reviewedToday;
  final String lectureDoneDate;
  final String quizDoneDate;
  final List<String> badges;

  static const int reviewGoal = 8;
  static const int dailyMinutesGoal = 25;

  HomeData copyWith({
    String? name,
    List<CourseModel>? courses,
    int? savedVocabularyCount,
    Map<String, int>? minutesByDay,
    Map<String, int>? lecturesByDay,
    int? streak,
    int? bestStreak,
    int? streakShields,
    String? lastActive,
    List<String>? knownWords,
    int? wordCursor,
    String? reviewDate,
    int? reviewedToday,
    String? lectureDoneDate,
    String? quizDoneDate,
    List<String>? badges,
  }) {
    return HomeData(
      name: name ?? this.name,
      courses: courses ?? this.courses,
      savedVocabularyCount: savedVocabularyCount ?? this.savedVocabularyCount,
      minutesByDay: minutesByDay ?? this.minutesByDay,
      lecturesByDay: lecturesByDay ?? this.lecturesByDay,
      streak: streak ?? this.streak,
      bestStreak: bestStreak ?? this.bestStreak,
      streakShields: streakShields ?? this.streakShields,
      lastActive: lastActive ?? this.lastActive,
      knownWords: knownWords ?? this.knownWords,
      wordCursor: wordCursor ?? this.wordCursor,
      reviewDate: reviewDate ?? this.reviewDate,
      reviewedToday: reviewedToday ?? this.reviewedToday,
      lectureDoneDate: lectureDoneDate ?? this.lectureDoneDate,
      quizDoneDate: quizDoneDate ?? this.quizDoneDate,
      badges: badges ?? this.badges,
    );
  }

  /// Streak as shown to the user: resets to 0 if yesterday was missed.
  int streakAt(DateTime now) {
    if (lastActive.isEmpty) return 0;
    final diff = DateTime(
      now.year,
      now.month,
      now.day,
    ).difference(parseDayKey(lastActive)).inDays;
    return diff <= 1 ? streak : 0;
  }

  int reviewedAt(DateTime now) => reviewDate == dayKey(now) ? reviewedToday : 0;

  bool lectureDoneAt(DateTime now) => lectureDoneDate == dayKey(now);

  bool quizDoneAt(DateTime now) => quizDoneDate == dayKey(now);

  /// Saturday-first week (Egypt) containing [now].
  List<DateTime> weekDays(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final sinceSaturday = (today.weekday + 1) % 7;
    final start = today.subtract(Duration(days: sinceSaturday));
    return [for (var i = 0; i < 7; i++) start.add(Duration(days: i))];
  }

  int minutesOn(DateTime d) => minutesByDay[dayKey(d)] ?? 0;

  int weekMinutes(DateTime now) =>
      weekDays(now).fold(0, (sum, d) => sum + minutesOn(d));

  int weekLectures(DateTime now) =>
      weekDays(now).fold(0, (sum, d) => sum + (lecturesByDay[dayKey(d)] ?? 0));

  CourseModel? get continueCourse {
    final active = courses.where((c) => !c.isFinished).toList();
    if (active.isEmpty) return null;
    active.sort((a, b) => b.touchedAt.compareTo(a.touchedAt));
    return active.first;
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'courses': [for (final c in courses) c.toJson()],
    'savedVocabularyCount': savedVocabularyCount,
    'minutesByDay': minutesByDay,
    'lecturesByDay': lecturesByDay,
    'streak': streak,
    'bestStreak': bestStreak,
    'streakShields': streakShields,
    'lastActive': lastActive,
    'knownWords': knownWords,
    'wordCursor': wordCursor,
    'reviewDate': reviewDate,
    'reviewedToday': reviewedToday,
    'lectureDoneDate': lectureDoneDate,
    'quizDoneDate': quizDoneDate,
    'badges': badges,
  };

  factory HomeData.fromJson(Map<String, dynamic> json) {
    Map<String, int> ints(Object? raw) => {
      for (final e in ((raw as Map?) ?? {}).entries)
        e.key as String: (e.value as num).toInt(),
    };
    return HomeData(
      name: json['name'] as String? ?? '',
      savedVocabularyCount:
          (json['savedVocabularyCount'] as num?)?.toInt() ?? 0,
      courses: [
        for (final c in (json['courses'] as List? ?? []))
          CourseModel.fromJson(Map<String, dynamic>.from(c as Map)),
      ],
      minutesByDay: ints(json['minutesByDay']),
      lecturesByDay: ints(json['lecturesByDay']),
      streak: (json['streak'] as num?)?.toInt() ?? 0,
      bestStreak: (json['bestStreak'] as num?)?.toInt() ?? 0,
      streakShields: (json['streakShields'] as num?)?.toInt() ?? 0,
      lastActive: json['lastActive'] as String? ?? '',
      knownWords: List<String>.from(json['knownWords'] as List? ?? []),
      wordCursor: (json['wordCursor'] as num?)?.toInt() ?? 0,
      reviewDate: json['reviewDate'] as String? ?? '',
      reviewedToday: (json['reviewedToday'] as num?)?.toInt() ?? 0,
      lectureDoneDate: json['lectureDoneDate'] as String? ?? '',
      quizDoneDate: json['quizDoneDate'] as String? ?? '',
      badges: List<String>.from(json['badges'] as List? ?? []),
    );
  }
}
