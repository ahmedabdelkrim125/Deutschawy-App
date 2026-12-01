import 'course_level.dart';

class CourseTrack {
  const CourseTrack({
    required this.id,
    required this.title,
    required this.subtitle,
    required this.levels,
    this.isBuiltIn = false,
  });

  final String id;
  final String title;
  final String subtitle;
  final List<CourseLevel> levels;
  final bool isBuiltIn;

  int get totalLessons =>
      levels.fold(0, (total, level) => total + level.lessons.length);

  int get completedLessons =>
      levels.fold(0, (total, level) => total + level.completedLessons);

  bool get hasProgress => levels.any(
    (level) => level.lessons.any(
      (lesson) => lesson.isCompleted || lesson.watchedSeconds > 0,
    ),
  );

  int get totalSeconds =>
      levels.fold(0, (total, level) => total + level.totalSeconds);

  int get completedSeconds => levels.fold(
    0,
    (total, level) =>
        total +
        level.lessons
            .where((lesson) => lesson.isCompleted)
            .fold(
              0,
              (seconds, lesson) =>
                  seconds +
                  (lesson.watchedSeconds > 0
                      ? lesson.watchedSeconds
                      : lesson.durationSeconds),
            ),
  );

  double get progress =>
      totalLessons == 0 ? 0 : completedLessons / totalLessons;

  double get totalHours => totalSeconds / 3600;

  double get completedHours => completedSeconds / 3600;

  bool isLevelLocked(int index) {
    if (index <= 0) return false;
    for (final level in levels.take(index)) {
      if (level.lessons.isEmpty ||
          level.completedLessons != level.lessons.length) {
        return true;
      }
    }
    return false;
  }

  CourseTrack withSequentialLocks() {
    var previousLevelsCompleted = true;
    final normalized = <CourseLevel>[];
    for (final level in levels) {
      final nextLevel = level.withUnlockedLessons(
        locked: !previousLevelsCompleted,
      );
      normalized.add(nextLevel);
      previousLevelsCompleted =
          previousLevelsCompleted &&
          nextLevel.lessons.isNotEmpty &&
          nextLevel.completedLessons == nextLevel.lessons.length;
    }
    return copyWith(levels: normalized);
  }

  CourseTrack copyWith({String? title, List<CourseLevel>? levels}) {
    return CourseTrack(
      id: id,
      title: title ?? this.title,
      subtitle: subtitle,
      levels: levels ?? this.levels,
      isBuiltIn: isBuiltIn,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subtitle': subtitle,
    'isBuiltIn': isBuiltIn,
    'levels': [for (final level in levels) level.toJson()],
  };

  factory CourseTrack.fromJson(Map<String, dynamic> json) => CourseTrack(
    id: json['id'] as String,
    title: json['title'] as String,
    subtitle: json['subtitle'] as String? ?? '',
    isBuiltIn: json['isBuiltIn'] as bool? ?? false,
    levels: [
      for (final level in (json['levels'] as List? ?? const []))
        CourseLevel.fromJson(Map<String, dynamic>.from(level as Map)),
    ],
  ).withSequentialLocks();
}
