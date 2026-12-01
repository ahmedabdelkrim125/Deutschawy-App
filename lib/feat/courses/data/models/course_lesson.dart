class CourseLesson {
  const CourseLesson({
    required this.id,
    required this.title,
    required this.videoId,
    required this.durationSeconds,
    this.isCompleted = false,
    this.isLocked = true,
    this.watchedSeconds = 0,
    this.quizAttempts = 0,
    this.bestQuizPercent = 0,
  });

  static const int quizPassPercent = 80;

  final String id;
  final String title;
  final String videoId;
  final int durationSeconds;
  final bool isCompleted;
  final bool isLocked;
  final int watchedSeconds;
  final int quizAttempts;
  final int bestQuizPercent;

  bool get hasWatchedEnough =>
      durationSeconds > 0 && watchedSeconds >= (durationSeconds * .9).ceil();

  bool acceptsQuizScore(int scorePercent) =>
      hasWatchedEnough &&
      scorePercent >= quizPassPercent &&
      scorePercent <= 100;

  CourseLesson copyWith({
    String? title,
    int? durationSeconds,
    bool? isCompleted,
    bool? isLocked,
    int? watchedSeconds,
    int? quizAttempts,
    int? bestQuizPercent,
  }) {
    return CourseLesson(
      id: id,
      title: title ?? this.title,
      videoId: videoId,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
      isLocked: isLocked ?? this.isLocked,
      watchedSeconds: watchedSeconds ?? this.watchedSeconds,
      quizAttempts: quizAttempts ?? this.quizAttempts,
      bestQuizPercent: bestQuizPercent ?? this.bestQuizPercent,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'videoId': videoId,
    'durationSeconds': durationSeconds,
    'isCompleted': isCompleted,
    'isLocked': isLocked,
    'watchedSeconds': watchedSeconds,
    'quizAttempts': quizAttempts,
    'bestQuizPercent': bestQuizPercent,
  };

  factory CourseLesson.fromJson(Map<String, dynamic> json) => CourseLesson(
    id: json['id'] as String,
    title: json['title'] as String,
    videoId: json['videoId'] as String,
    durationSeconds: (json['durationSeconds'] as num?)?.toInt() ?? 0,
    isCompleted: json['isCompleted'] as bool? ?? false,
    isLocked: json['isLocked'] as bool? ?? true,
    watchedSeconds: (json['watchedSeconds'] as num?)?.toInt() ?? 0,
    quizAttempts: (json['quizAttempts'] as num?)?.toInt() ?? 0,
    bestQuizPercent: (json['bestQuizPercent'] as num?)?.toInt() ?? 0,
  );
}
