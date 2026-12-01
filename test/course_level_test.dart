import 'package:deutschawy/feat/courses/data/models/course_level.dart';
import 'package:deutschawy/feat/courses/data/models/course_lesson.dart';
import 'package:deutschawy/feat/courses/data/models/course_track.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a partially watched lesson counts as course progress', () {
    const course = CourseTrack(
      id: 'course',
      title: 'Course',
      subtitle: '',
      levels: [
        CourseLevel(
          id: 'a1',
          title: 'A1',
          lessons: [
            CourseLesson(
              id: 'lesson',
              videoId: 'video',
              title: 'Lesson',
              durationSeconds: 100,
              watchedSeconds: 1,
            ),
          ],
        ),
      ],
    );

    expect(course.hasProgress, isTrue);
  });

  test('unlocks only the first incomplete lesson in a level', () {
    final level = CourseLevel(
      id: 'a1',
      title: 'A1',
      lessons: [
        const CourseLesson(
          id: 'one',
          videoId: 'one',
          title: 'Lesson one',
          durationSeconds: 600,
        ),
        const CourseLesson(
          id: 'two',
          videoId: 'two',
          title: 'Lesson two',
          durationSeconds: 1200,
        ),
        const CourseLesson(
          id: 'three',
          videoId: 'three',
          title: 'Lesson three',
          durationSeconds: 1800,
        ),
      ],
    ).withUnlockedLessons();

    expect(level.lessons.map((lesson) => lesson.isLocked), [false, true, true]);

    final nextLevel = level
        .copyWith(
          lessons: [
            level.lessons.first.copyWith(isCompleted: true),
            ...level.lessons.skip(1),
          ],
        )
        .withUnlockedLessons();
    expect(nextLevel.lessons.map((lesson) => lesson.isLocked), [
      false,
      false,
      true,
    ]);
  });

  test(
    'keeps later levels locked until every lesson in earlier levels passes',
    () {
      final course = CourseTrack(
        id: 'course',
        title: 'Course',
        subtitle: '',
        levels: [
          CourseLevel(
            id: 'a1',
            title: 'A1',
            lessons: [
              const CourseLesson(
                id: 'a1-1',
                videoId: 'a1-1',
                title: 'A1 lesson 1',
                durationSeconds: 100,
              ),
              const CourseLesson(
                id: 'a1-2',
                videoId: 'a1-2',
                title: 'A1 lesson 2',
                durationSeconds: 100,
              ),
            ],
          ),
          CourseLevel(
            id: 'a2',
            title: 'A2',
            lessons: [
              const CourseLesson(
                id: 'a2-1',
                videoId: 'a2-1',
                title: 'A2 lesson 1',
                durationSeconds: 100,
              ),
            ],
          ),
        ],
      ).withSequentialLocks();

      expect(course.isLevelLocked(0), isFalse);
      expect(course.isLevelLocked(1), isTrue);
      expect(course.levels[1].lessons.single.isLocked, isTrue);

      final a1 = course.levels.first;
      final finished = course
          .copyWith(
            levels: [
              a1.copyWith(
                lessons: [
                  for (final lesson in a1.lessons)
                    lesson.copyWith(isCompleted: true),
                ],
              ),
              course.levels[1],
            ],
          )
          .withSequentialLocks();

      expect(finished.isLevelLocked(1), isFalse);
      expect(finished.levels[1].lessons.single.isLocked, isFalse);
    },
  );

  test('a quiz cannot pass until 90 percent of a lesson was watched', () {
    const lesson = CourseLesson(
      id: 'lesson',
      videoId: 'lesson',
      title: 'Lesson',
      durationSeconds: 100,
      watchedSeconds: 89,
    );
    expect(lesson.acceptsQuizScore(100), isFalse);
    expect(lesson.copyWith(watchedSeconds: 90).acceptsQuizScore(80), isTrue);
    expect(lesson.copyWith(watchedSeconds: 90).acceptsQuizScore(79), isFalse);
  });

  test('watch and quiz progress survives local serialization', () {
    const lesson = CourseLesson(
      id: 'lesson',
      videoId: 'lesson',
      title: 'Lesson',
      durationSeconds: 100,
      watchedSeconds: 95,
      quizAttempts: 2,
      bestQuizPercent: 80,
    );

    final restored = CourseLesson.fromJson(lesson.toJson());
    expect(restored.watchedSeconds, 95);
    expect(restored.quizAttempts, 2);
    expect(restored.bestQuizPercent, 80);
  });

  test('course progress and studied hours use actual lesson durations', () {
    const course = CourseTrack(
      id: 'a1',
      title: 'A1',
      subtitle: '',
      levels: [
        CourseLevel(
          id: 'level-a1',
          title: 'A1',
          lessons: [
            CourseLesson(
              id: 'one',
              videoId: 'one',
              title: 'Lesson one',
              durationSeconds: 3600,
              isCompleted: true,
            ),
            CourseLesson(
              id: 'two',
              videoId: 'two',
              title: 'Lesson two',
              durationSeconds: 10800,
            ),
          ],
        ),
      ],
    );

    expect(course.progress, .5);
    expect(course.totalHours, 4);
    expect(course.completedHours, 1);
  });
}
