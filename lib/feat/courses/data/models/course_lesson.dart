import 'watch_coverage.dart';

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
    this.segments = '',
    this.resumeSeconds = 0,
    this.touchedAt = 0,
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
  final String segments;
  final int resumeSeconds;
  final int touchedAt;

  WatchCoverage get coverage => segments.isNotEmpty
      ? WatchCoverage.decode(segments)
      : WatchCoverage.upTo(watchedSeconds);

  double get watchedFraction => durationSeconds <= 0
      ? 0
      : (watchedSeconds / durationSeconds).clamp(0.0, 1.0).toDouble();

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
    String? segments,
    int? resumeSeconds,
    int? touchedAt,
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
      segments: segments ?? this.segments,
      resumeSeconds: resumeSeconds ?? this.resumeSeconds,
      touchedAt: touchedAt ?? this.touchedAt,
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
    'segments': segments,
    'resumeSeconds': resumeSeconds,
    'touchedAt': touchedAt,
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
    segments: json['segments'] as String? ?? '',
    resumeSeconds: (json['resumeSeconds'] as num?)?.toInt() ?? 0,
    touchedAt: (json['touchedAt'] as num?)?.toInt() ?? 0,
  );
}
