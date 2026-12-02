import 'models/course_lesson.dart';
import 'models/course_level.dart';
import 'models/course_track.dart';

class LessonRef {
  const LessonRef({
    required this.course,
    required this.level,
    required this.lesson,
  });

  final CourseTrack course;
  final CourseLevel level;
  final CourseLesson lesson;
}

LessonRef? findContinueTarget(List<CourseTrack> courses) {
  LessonRef? recent;
  LessonRef? first;
  for (final course in courses) {
    for (final level in course.levels) {
      for (final lesson in level.lessons) {
        if (lesson.isLocked || lesson.isCompleted) continue;
        final ref = LessonRef(course: course, level: level, lesson: lesson);
        first ??= ref;
        if (lesson.touchedAt > 0 &&
            (recent == null || lesson.touchedAt > recent.lesson.touchedAt)) {
          recent = ref;
        }
      }
    }
  }
  return recent ?? first;
}

LessonRef? currentLessonOf(CourseTrack course) {
  for (final level in course.levels) {
    for (final lesson in level.lessons) {
      if (!lesson.isLocked && !lesson.isCompleted) {
        return LessonRef(course: course, level: level, lesson: lesson);
      }
    }
  }
  return null;
}

LessonRef? nextLessonAfter(
  CourseTrack course,
  String levelId,
  String lessonId,
) {
  var found = false;
  for (final level in course.levels) {
    for (final lesson in level.lessons) {
      if (found) {
        if (lesson.isLocked) return null;
        return LessonRef(course: course, level: level, lesson: lesson);
      }
      if (level.id == levelId && lesson.id == lessonId) found = true;
    }
  }
  return null;
}
