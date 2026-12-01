import 'course_lesson.dart';

class CourseLevel {
  const CourseLevel({
    required this.id,
    required this.title,
    this.playlistUrl,
    this.sourceUrl,
    this.lessons = const [],
  });

  final String id;
  final String title;
  final String? playlistUrl;
  final String? sourceUrl;
  final List<CourseLesson> lessons;

  int get totalSeconds =>
      lessons.fold(0, (total, lesson) => total + lesson.durationSeconds);

  int get completedLessons =>
      lessons.where((lesson) => lesson.isCompleted).length;

  double get progress =>
      lessons.isEmpty ? 0 : completedLessons / lessons.length;

  CourseLevel withUnlockedLessons({bool locked = false}) {
    var previousCompleted = !locked;
    final normalized = <CourseLesson>[];
    for (final lesson in lessons) {
      final isLocked = !lesson.isCompleted && (locked || !previousCompleted);
      normalized.add(lesson.copyWith(isLocked: isLocked));
      previousCompleted = lesson.isCompleted;
    }
    return copyWith(lessons: normalized);
  }

  CourseLevel copyWith({
    String? title,
    String? playlistUrl,
    String? sourceUrl,
    List<CourseLesson>? lessons,
  }) {
    return CourseLevel(
      id: id,
      title: title ?? this.title,
      playlistUrl: playlistUrl ?? this.playlistUrl,
      sourceUrl: sourceUrl ?? this.sourceUrl,
      lessons: lessons ?? this.lessons,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'playlistUrl': playlistUrl,
    'sourceUrl': sourceUrl,
    'lessons': [for (final lesson in lessons) lesson.toJson()],
  };

  factory CourseLevel.fromJson(Map<String, dynamic> json) => CourseLevel(
    id: json['id'] as String,
    title: json['title'] as String,
    playlistUrl: json['playlistUrl'] as String?,
    sourceUrl: json['sourceUrl'] as String?,
    lessons: [
      for (final lesson in (json['lessons'] as List? ?? const []))
        CourseLesson.fromJson(Map<String, dynamic>.from(lesson as Map)),
    ],
  ).withUnlockedLessons();
}
